# 🔒 Security Guide — Zanaty Platform

Comprehensive security practices and guidelines.

---

## Security Architecture

### Defense in Depth
We implement multiple layers of security:
1. **Network Layer** — Firewalls, rate limiting, DDoS protection
2. **Application Layer** — Input validation, authentication, authorization
3. **Data Layer** — Encryption, secure storage, backups
4. **Infrastructure Layer** — Secure hosting, monitoring, logging

---

## Authentication & Authorization

### JWT Token Security

**Token Generation:**
```javascript
const jwt = require('jsonwebtoken');

const generateToken = (userId) => {
  return jwt.sign(
    { id: userId },
    process.env.JWT_SECRET,
    {
      expiresIn: '7d',
      issuer: 'zanaty-platform',
      audience: 'zanaty-users',
    }
  );
};
```

**Best Practices:**
- ✅ Use strong secrets (min 32 characters)
- ✅ Set reasonable expiration times
- ✅ Rotate secrets periodically
- ✅ Store tokens securely (httpOnly cookies for web)
- ❌ Never expose tokens in URLs
- ❌ Never store sensitive data in tokens

### Password Security

**Hashing with bcrypt:**
```javascript
const bcrypt = require('bcryptjs');

// Hash password (cost factor: 12)
const hashPassword = async (password) => {
  return await bcrypt.hash(password, 12);
};

// Verify password
const verifyPassword = async (password, hash) => {
  return await bcrypt.compare(password, hash);
};
```

**Password Requirements:**
- Minimum 8 characters
- At least 1 uppercase letter
- At least 1 lowercase letter
- At least 1 number
- Optional: 1 special character

**Password Policy:**
```javascript
const validatePassword = (password) => {
  const regex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[a-zA-Z\d@$!%*?&]{8,}$/;
  return regex.test(password);
};
```

### Multi-Factor Authentication (Future Enhancement)

```javascript
const speakeasy = require('speakeasy');
const QRCode = require('qrcode');

// Generate MFA secret
const generateMFASecret = async (user) => {
  const secret = speakeasy.generateSecret({
    name: `Zanaty Platform (${user.email})`,
    length: 32,
  });
  
  const qrCodeUrl = await QRCode.toDataURL(secret.otpauth_url);
  
  return { secret: secret.base32, qrCode: qrCodeUrl };
};

// Verify MFA token
const verifyMFAToken = (secret, token) => {
  return speakeasy.totp.verify({
    secret,
    encoding: 'base32',
    token,
    window: 2,
  });
};
```

---

## Input Validation & Sanitization

### Express Validator

```javascript
const { body, validationResult } = require('express-validator');

const validateRegistration = [
  body('email')
    .isEmail()
    .normalizeEmail()
    .withMessage('Valid email required'),
  body('password')
    .isLength({ min: 8 })
    .matches(/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)/)
    .withMessage('Password must be at least 8 characters with uppercase, lowercase, and number'),
  body('name')
    .trim()
    .isLength({ min: 2, max: 50 })
    .escape()
    .withMessage('Name must be 2-50 characters'),
];

router.post('/register', validateRegistration, (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }
  // Process registration
});
```

### NoSQL Injection Prevention

```javascript
const mongoSanitize = require('express-mongo-sanitize');

// Remove $ and . from user input
app.use(mongoSanitize({
  replaceWith: '_',
  onSanitize: ({ req, key }) => {
    console.warn(`Potential NoSQL injection detected: ${key}`);
  },
}));

// Additional validation
const sanitizeQuery = (query) => {
  const sanitized = {};
  for (const [key, value] of Object.entries(query)) {
    if (typeof value === 'string') {
      sanitized[key] = value.replace(/[${}]/g, '');
    } else {
      sanitized[key] = value;
    }
  }
  return sanitized;
};
```

### XSS Prevention

```javascript
const xss = require('xss');

// Frontend sanitization
const sanitizeHTML = (dirty) => {
  return xss(dirty, {
    whiteList: {
      p: [],
      b: [],
      i: [],
      u: [],
      strong: [],
      em: [],
      br: [],
    },
  });
};

// React automatically escapes
function Component({ userInput }) {
  return <div>{userInput}</div>; // Safe by default
}

// For dangerouslySetInnerHTML
import DOMPurify from 'dompurify';

function Component({ html }) {
  return <div dangerouslySetInnerHTML={{ __html: DOMPurify.sanitize(html) }} />;
}
```

---

## CORS Configuration

```javascript
const cors = require('cors');

const corsOptions = {
  origin: (origin, callback) => {
    const whitelist = [
      process.env.FRONTEND_URL,
      'https://zanaty-platform.com',
      'https://www.zanaty-platform.com',
    ];
    
    if (!origin || whitelist.includes(origin)) {
      callback(null, true);
    } else {
      callback(new Error('Not allowed by CORS'));
    }
  },
  credentials: true,
  optionsSuccessStatus: 200,
  maxAge: 86400, // 24 hours
};

app.use(cors(corsOptions));
```

---

## Rate Limiting

### Global Rate Limiting

```javascript
const rateLimit = require('express-rate-limit');
const RedisStore = require('rate-limit-redis');

const limiter = rateLimit({
  store: new RedisStore({
    client: redisClient,
    prefix: 'rl:',
  }),
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100,
  message: 'Too many requests from this IP, please try again later.',
  standardHeaders: true,
  legacyHeaders: false,
  handler: (req, res) => {
    res.status(429).json({
      success: false,
      error: 'Rate limit exceeded',
      retryAfter: req.rateLimit.resetTime,
    });
  },
});

app.use('/api/', limiter);
```

### Endpoint-Specific Limits

```javascript
// Strict limit for authentication
const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 5,
  skipSuccessfulRequests: true,
});

router.post('/login', authLimiter, authController.login);

// Relaxed limit for public content
const publicLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 200,
});

router.get('/businesses', publicLimiter, businessController.list);
```

---

## SQL/NoSQL Injection Prevention

### Parameterized Queries

```javascript
// ✅ SAFE: Using Mongoose
const user = await User.findOne({ email: req.body.email });

// ✅ SAFE: Parameterized
const user = await User.findOne({ email: { $eq: req.body.email } });

// ❌ UNSAFE: String concatenation
const query = `db.users.find({ email: '${req.body.email}' })`;

// ✅ SAFE: Sanitize input
const email = validator.normalizeEmail(req.body.email);
const user = await User.findOne({ email });
```

---

## File Upload Security

### Secure File Handling

```javascript
const multer = require('multer');
const path = require('path');
const crypto = require('crypto');

const storage = multer.diskStorage({
  destination: './uploads',
  filename: (req, file, cb) => {
    const uniqueName = crypto.randomBytes(16).toString('hex');
    const ext = path.extname(file.originalname);
    cb(null, `${uniqueName}${ext}`);
  },
});

const fileFilter = (req, file, cb) => {
  // Whitelist approach
  const allowedTypes = ['image/jpeg', 'image/png', 'image/webp'];
  const allowedExts = ['.jpg', '.jpeg', '.png', '.webp'];
  
  const ext = path.extname(file.originalname).toLowerCase();
  
  if (allowedTypes.includes(file.mimetype) && allowedExts.includes(ext)) {
    cb(null, true);
  } else {
    cb(new Error('Invalid file type'), false);
  }
};

const upload = multer({
  storage,
  fileFilter,
  limits: {
    fileSize: 5 * 1024 * 1024, // 5MB
    files: 5,
  },
});

// Virus scanning (optional)
const NodeClam = require('clamscan');
const clam = new NodeClam().init();

const scanFile = async (filePath) => {
  const { isInfected } = await clam.scanFile(filePath);
  if (isInfected) {
    fs.unlinkSync(filePath);
    throw new Error('Infected file detected');
  }
};
```

---

## HTTPS & Security Headers

### SSL/TLS Configuration

```javascript
const https = require('https');
const fs = require('fs');

const options = {
  key: fs.readFileSync('ssl/private-key.pem'),
  cert: fs.readFileSync('ssl/certificate.pem'),
  ca: fs.readFileSync('ssl/ca-bundle.pem'),
  // Modern ciphers only
  ciphers: 'ECDHE-RSA-AES128-GCM-SHA256:ECDHE-RSA-AES256-GCM-SHA384',
  honorCipherOrder: true,
  minVersion: 'TLSv1.2',
};

https.createServer(options, app).listen(443);
```

### Security Headers (Helmet)

```javascript
const helmet = require('helmet');

app.use(helmet({
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ["'self'"],
      styleSrc: ["'self'", "'unsafe-inline'", 'fonts.googleapis.com'],
      fontSrc: ["'self'", 'fonts.gstatic.com'],
      imgSrc: ["'self'", 'data:', 'https:'],
      scriptSrc: ["'self'"],
      connectSrc: ["'self'", process.env.API_URL],
    },
  },
  hsts: {
    maxAge: 31536000,
    includeSubDomains: true,
    preload: true,
  },
  frameguard: { action: 'deny' },
  xssFilter: true,
  noSniff: true,
  referrerPolicy: { policy: 'strict-origin-when-cross-origin' },
}));
```

---

## Logging & Monitoring

### Security Event Logging

```javascript
const winston = require('winston');

const securityLogger = winston.createLogger({
  level: 'info',
  format: winston.format.json(),
  transports: [
    new winston.transports.File({ filename: 'security.log' }),
  ],
});

// Log security events
const logSecurityEvent = (type, req, details) => {
  securityLogger.info({
    type,
    timestamp: new Date().toISOString(),
    ip: req.ip,
    userAgent: req.get('user-agent'),
    user: req.user?.id,
    details,
  });
};

// Usage
app.post('/login', (req, res) => {
  // ... authentication logic
  if (loginFailed) {
    logSecurityEvent('FAILED_LOGIN', req, { email: req.body.email });
  }
});
```

### Failed Login Tracking

```javascript
const loginAttempts = new Map();

const trackFailedLogin = (email) => {
  const key = email.toLowerCase();
  const attempts = loginAttempts.get(key) || { count: 0, firstAttempt: Date.now() };
  
  attempts.count++;
  loginAttempts.set(key, attempts);
  
  // Lock after 5 failed attempts
  if (attempts.count >= 5) {
    const lockDuration = 30 * 60 * 1000; // 30 minutes
    if (Date.now() - attempts.firstAttempt < lockDuration) {
      throw new Error('Account temporarily locked due to multiple failed login attempts');
    } else {
      // Reset after lock duration
      loginAttempts.delete(key);
    }
  }
};
```

---

## Data Encryption

### Encryption at Rest

```javascript
const crypto = require('crypto');

const algorithm = 'aes-256-gcm';
const key = Buffer.from(process.env.ENCRYPTION_KEY, 'hex');

const encrypt = (text) => {
  const iv = crypto.randomBytes(16);
  const cipher = crypto.createCipheriv(algorithm, key, iv);
  
  let encrypted = cipher.update(text, 'utf8', 'hex');
  encrypted += cipher.final('hex');
  
  const authTag = cipher.getAuthTag();
  
  return {
    encrypted,
    iv: iv.toString('hex'),
    authTag: authTag.toString('hex'),
  };
};

const decrypt = (encrypted, iv, authTag) => {
  const decipher = crypto.createDecipheriv(
    algorithm,
    key,
    Buffer.from(iv, 'hex')
  );
  
  decipher.setAuthTag(Buffer.from(authTag, 'hex'));
  
  let decrypted = decipher.update(encrypted, 'hex', 'utf8');
  decrypted += decipher.final('utf8');
  
  return decrypted;
};

// Usage for sensitive data
userSchema.pre('save', function(next) {
  if (this.isModified('sensitiveData')) {
    const { encrypted, iv, authTag } = encrypt(this.sensitiveData);
    this.sensitiveData = encrypted;
    this.sensitiveDataIV = iv;
    this.sensitiveDataAuthTag = authTag;
  }
  next();
});
```

### Encryption in Transit

Always use HTTPS in production:
```javascript
// Redirect HTTP to HTTPS
app.use((req, res, next) => {
  if (req.secure || req.headers['x-forwarded-proto'] === 'https') {
    next();
  } else {
    res.redirect(`https://${req.headers.host}${req.url}`);
  }
});
```

---

## Dependency Security

### Regular Updates

```bash
# Check for vulnerabilities
npm audit

# Fix vulnerabilities
npm audit fix

# Check outdated packages
npm outdated

# Update packages
npm update
```

### Automated Scanning

**Snyk Integration:**
```bash
npm install -g snyk
snyk auth
snyk test
snyk monitor
```

**Dependabot (GitHub):**
```yaml
# .github/dependabot.yml
version: 2
updates:
  - package-ecosystem: "npm"
    directory: "/backend"
    schedule:
      interval: "weekly"
    open-pull-requests-limit: 10
  
  - package-ecosystem: "npm"
    directory: "/frontend"
    schedule:
      interval: "weekly"
    open-pull-requests-limit: 10
```

---

## Security Checklist

### Development
- [ ] Use environment variables for secrets
- [ ] Never commit secrets to git
- [ ] Validate all user input
- [ ] Sanitize data before database queries
- [ ] Use parameterized queries
- [ ] Implement rate limiting
- [ ] Use HTTPS in production
- [ ] Set secure HTTP headers
- [ ] Enable CORS with whitelist

### Authentication
- [ ] Hash passwords with bcrypt (cost >= 12)
- [ ] Use JWT with expiration
- [ ] Implement refresh tokens
- [ ] Add MFA for admin accounts
- [ ] Track failed login attempts
- [ ] Implement account lockout
- [ ] Use httpOnly cookies for tokens

### Data Protection
- [ ] Encrypt sensitive data at rest
- [ ] Use HTTPS for data in transit
- [ ] Implement data backups
- [ ] Secure file uploads
- [ ] Validate file types
- [ ] Scan uploads for malware

### Monitoring
- [ ] Log security events
- [ ] Monitor failed logins
- [ ] Set up alerts for suspicious activity
- [ ] Regular security audits
- [ ] Penetration testing
- [ ] Vulnerability scanning

### Compliance
- [ ] GDPR compliance (EU users)
- [ ] Data retention policies
- [ ] User data export/deletion
- [ ] Privacy policy
- [ ] Terms of service
- [ ] Cookie consent

---

## Incident Response Plan

### 1. Detection
- Monitor logs for anomalies
- Set up automated alerts
- Review security reports

### 2. Containment
- Isolate affected systems
- Revoke compromised credentials
- Block malicious IPs

### 3. Eradication
- Remove malware/backdoors
- Patch vulnerabilities
- Update security measures

### 4. Recovery
- Restore from backups
- Verify system integrity
- Gradual service restoration

### 5. Post-Incident
- Document the incident
- Update security procedures
- Communicate with stakeholders
- Implement preventive measures

---

## Security Resources

### Tools
- **OWASP ZAP**: Web application security scanner
- **Burp Suite**: Security testing
- **Snyk**: Dependency scanning
- **SonarQube**: Code quality & security

### References
- OWASP Top 10: https://owasp.org/Top10/
- OWASP Cheat Sheets: https://cheatsheetseries.owasp.org/
- CWE Top 25: https://cwe.mitre.org/top25/
- NIST Cybersecurity Framework: https://nist.gov/cyberframework

### Training
- OWASP WebGoat: https://owasp.org/www-project-webgoat/
- PentesterLab: https://pentesterlab.com/
- HackTheBox: https://hackthebox.com/

---

## Reporting Security Issues

If you discover a security vulnerability, please email: security@zanaty.com

**Please do not:**
- Open a public GitHub issue
- Disclose the vulnerability publicly
- Test the vulnerability on production systems

We will respond within 24 hours and work with you to address the issue responsibly.
