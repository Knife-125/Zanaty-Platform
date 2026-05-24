# 🚀 Deployment Guide — Zanaty Platform

Complete guide to deploy Zanaty Platform to production environments.

---

## Option 1: Railway.app (Recommended for Beginners)

Railway is the easiest way to deploy full-stack applications with zero configuration.

### Prerequisites
- GitHub account
- Railway account (free tier available at railway.app)

### Steps

1. **Push code to GitHub**
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   git branch -M main
   git remote add origin https://github.com/your-username/zanaty-platform.git
   git push -u origin main
   ```

2. **Connect Railway**
   - Go to railway.app and sign up
   - Click "New Project" → "Deploy from GitHub"
   - Select your `zanaty-platform` repository
   - Railway auto-detects monorepo structure

3. **Configure Backend Service**
   - Service name: `api`
   - Environment variables:
     ```
     NODE_ENV=production
     MONGODB_URI=your_mongodb_atlas_uri
     JWT_SECRET=generate_a_long_random_string_here
     FRONTEND_URL=https://your-railway-domain.railway.app
     PORT=5000
     ```

4. **Configure Frontend Service**
   - Service name: `web`
   - Build command: `cd frontend && npm install && npm run build`
   - Start command: `cd frontend && npm run preview`
   - Root directory: `frontend`

5. **Connect MongoDB**
   - In Railway dashboard: Add service → MongoDB
   - MongoDB automatically sets `MONGODB_URI` environment variable

6. **Deploy**
   - Click "Deploy" button
   - Wait 3-5 minutes for deployment

### Accessing Your App
```
Frontend: https://your-railway-domain.railway.app
API: https://api-your-railway-domain.railway.app/api/health
```

---

## Option 2: Heroku (Classic PaaS)

Heroku offers free tier (with limitations) and paid dynos.

### Prerequisites
- Heroku CLI installed
- Heroku account

### Steps

1. **Prepare project**
   ```bash
   # Create Procfile in root
   echo 'web: cd backend && npm start' > Procfile
   
   # Create heroku.yml for monorepo
   ```

2. **Login to Heroku**
   ```bash
   heroku login
   ```

3. **Create app**
   ```bash
   heroku create your-zanaty-app
   ```

4. **Set environment variables**
   ```bash
   heroku config:set NODE_ENV=production
   heroku config:set MONGODB_URI=your_mongodb_uri
   heroku config:set JWT_SECRET=your_secret_key
   heroku config:set FRONTEND_URL=https://your-zanaty-app.herokuapp.com
   ```

5. **Add MongoDB addon**
   ```bash
   heroku addons:create mongolab:sandbox
   ```

6. **Deploy**
   ```bash
   git push heroku main
   ```

7. **View logs**
   ```bash
   heroku logs --tail
   ```

---

## Option 3: DigitalOcean App Platform

DigitalOcean offers managed app deployment with good performance.

### Steps

1. **Create GitHub token**
   - GitHub → Settings → Developer settings → Personal access tokens
   - Copy token with `repo` and `admin:repo_hook` permissions

2. **Connect DigitalOcean**
   - Login to DigitalOcean
   - App Platform → Create App
   - Choose GitHub and authorize
   - Select `zanaty-platform` repository

3. **Configure services**
   
   **Backend Service:**
   - Source: `backend` directory
   - Build command: `npm install`
   - Run command: `node server.js`
   - Environment:
     ```
     NODE_ENV=production
     MONGODB_URI=${DB_CONNECTION_STRING}
     JWT_SECRET=${JWT_SECRET}
     FRONTEND_URL=${APP_DOMAIN}
     ```

   **Frontend Service:**
   - Source: `frontend` directory
   - Build command: `npm install && npm run build`
   - Run command: `npm run preview`
   - HTTP Port: 5173

4. **Add database**
   - Add component → Database → MongoDB
   - Set `DB_CONNECTION_STRING` as environment variable

5. **Deploy**
   - Click "Create Resources"
   - DigitalOcean deploys automatically

---

## Option 4: Self-Hosted (VPS)

For maximum control, deploy on a VPS (DigitalOcean, Linode, AWS EC2, etc.)

### Prerequisites
- VPS with Ubuntu 22.04
- Domain name
- SSH access

### Steps

1. **Connect to VPS**
   ```bash
   ssh root@your_vps_ip
   ```

2. **Update system**
   ```bash
   apt update && apt upgrade -y
   apt install -y curl wget git build-essential
   ```

3. **Install Node.js**
   ```bash
   curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
   apt install -y nodejs
   node --version
   ```

4. **Install MongoDB**
   ```bash
   wget -qO - https://www.mongodb.org/static/pgp/server-7.0.asc | apt-key add -
   echo "deb [ arch=amd64 ] https://repo.mongodb.org/apt/ubuntu focal/mongodb-org/7.0 multiverse" | tee /etc/apt/sources.list.d/mongodb-org-7.0.list
   apt update
   apt install -y mongodb-org
   systemctl start mongod
   systemctl enable mongod
   ```

5. **Install Nginx**
   ```bash
   apt install -y nginx
   systemctl start nginx
   systemctl enable nginx
   ```

6. **Clone and setup application**
   ```bash
   cd /var/www
   git clone https://github.com/your-username/zanaty-platform.git
   cd zanaty-platform
   
   # Backend setup
   cd backend
   npm install --production
   cp .env.example .env
   # Edit .env with production values
   
   # Frontend build
   cd ../frontend
   npm install
   npm run build
   ```

7. **Configure Nginx**
   ```bash
   cat > /etc/nginx/sites-available/zanaty << 'EOF'
   server {
       listen 80;
       server_name your-domain.com www.your-domain.com;

       # Frontend
       location / {
           root /var/www/zanaty-platform/frontend/dist;
           try_files $uri $uri/ /index.html;
           add_header Cache-Control "public, max-age=3600";
       }

       # API
       location /api {
           proxy_pass http://localhost:5000;
           proxy_http_version 1.1;
           proxy_set_header Upgrade $http_upgrade;
           proxy_set_header Connection 'upgrade';
           proxy_set_header Host $host;
           proxy_cache_bypass $http_upgrade;
           proxy_set_header X-Real-IP $remote_addr;
           proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
           proxy_set_header X-Forwarded-Proto $scheme;
       }
   }
   EOF

   ln -s /etc/nginx/sites-available/zanaty /etc/nginx/sites-enabled/
   nginx -t
   systemctl reload nginx
   ```

8. **Setup SSL with Certbot**
   ```bash
   apt install -y certbot python3-certbot-nginx
   certbot --nginx -d your-domain.com -d www.your-domain.com
   ```

9. **Create PM2 ecosystem file**
   ```bash
   cd /var/www/zanaty-platform
   cat > ecosystem.config.js << 'EOF'
   module.exports = {
     apps: [
       {
         name: 'zanaty-api',
         script: './backend/server.js',
         instances: 'max',
         exec_mode: 'cluster',
         env: {
           NODE_ENV: 'production',
           PORT: 5000,
         },
         error_file: '/var/log/zanaty-api-error.log',
         out_file: '/var/log/zanaty-api-out.log',
         log_date_format: 'YYYY-MM-DD HH:mm:ss Z',
       },
     ],
   };
   EOF
   ```

10. **Install PM2**
    ```bash
    npm install -g pm2
    pm2 start ecosystem.config.js
    pm2 save
    pm2 startup
    ```

11. **Setup backups**
    ```bash
    # Daily MongoDB backup
    0 2 * * * mongodump --uri="mongodb://localhost:27017/zanaty_platform" --out=/backups/zanaty-$(date +\%Y\%m\%d)
    ```

---

## Production Checklist

- [ ] Update `.env` with secure production values
- [ ] Enable HTTPS/SSL certificate
- [ ] Setup database backups (daily)
- [ ] Configure rate limiting (enabled)
- [ ] Enable CORS with whitelist
- [ ] Setup error logging service (Sentry, LogRocket)
- [ ] Enable CDN for static assets (Cloudflare)
- [ ] Setup uptime monitoring (Uptime Robot)
- [ ] Configure email service for notifications
- [ ] Setup health checks and alerts
- [ ] Test all critical user flows
- [ ] Configure analytics (Google Analytics, Segment)
- [ ] Setup performance monitoring
- [ ] Configure automated deployments
- [ ] Document runbook for incidents

---

## Monitoring & Maintenance

### Logs
```bash
# Railway
railway logs

# Heroku
heroku logs --tail

# VPS (PM2)
pm2 logs
pm2 monit
```

### Database Backups
```bash
# Manual backup
mongodump --uri="$MONGODB_URI" --out=./backup-$(date +%Y%m%d)

# List backups
ls -la backup-*

# Restore
mongorestore ./backup-20240518
```

### Restart Application
```bash
# Railway: Auto restarts on git push
# Heroku: heroku restart
# VPS: pm2 restart zanaty-api
```

---

## Troubleshooting

### High Memory Usage
```bash
# VPS: Increase swap
fallocate -l 2G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
```

### Connection Refused
```bash
# Check if API is running
curl http://localhost:5000/api/health

# Check logs
pm2 logs zanaty-api
```

### Database Connection Error
```bash
# Test MongoDB connection
mongosh "$MONGODB_URI"

# Verify credentials in .env
```

---

## Performance Optimization

### Frontend
```javascript
// vite.config.js - Enable compression
build: {
  minify: 'terser',
  rollupOptions: {
    output: { manualChunks: {...} }
  }
}
```

### Backend
```javascript
// Use Redis for caching
const redis = require('redis');
const client = redis.createClient(process.env.REDIS_URL);

// Cache expensive queries
app.get('/api/businesses', async (req, res) => {
  const cached = await client.get('businesses:all');
  if (cached) return res.json(JSON.parse(cached));
  
  const data = await Business.find();
  await client.setex('businesses:all', 3600, JSON.stringify(data));
  res.json(data);
});
```

### Database
```javascript
// Add indexes
db.businesses.createIndex({ "status": 1, "type": 1 })
db.listings.createIndex({ "businessId": 1 })
db.users.createIndex({ "email": 1 }, { unique: true })
```

---

## Getting Help

- Railway docs: railway.app/docs
- Heroku docs: devcenter.heroku.com
- DigitalOcean: docs.digitalocean.com
- MongoDB Atlas: docs.mongodb.com/atlas
