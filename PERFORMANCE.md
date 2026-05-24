# ⚡ Performance Optimization — Zanaty Platform

Comprehensive guide to monitoring and optimizing performance.

---

## Performance Metrics

### Target Metrics
- **LCP** (Largest Contentful Paint): < 2.5s
- **FID** (First Input Delay): < 100ms
- **CLS** (Cumulative Layout Shift): < 0.1
- **TTI** (Time to Interactive): < 3.5s
- **API Response Time**: < 200ms (p95)
- **Database Queries**: < 100ms (p95)

---

## Frontend Optimization

### 1. Code Splitting

**Lazy load routes:**
```javascript
// App.jsx
import { lazy, Suspense } from 'react';

const AdminDashboard = lazy(() => import('./pages/dashboard/AdminDashboard'));
const Analytics = lazy(() => import('./pages/dashboard/Analytics'));

function App() {
  return (
    <Suspense fallback={<LoadingSpinner />}>
      <Routes>
        <Route path="/admin" element={<AdminDashboard />} />
        <Route path="/analytics" element={<Analytics />} />
      </Routes>
    </Suspense>
  );
}
```

**Component-level code splitting:**
```javascript
const HeavyChart = lazy(() => import('./components/HeavyChart'));

function Dashboard() {
  return (
    <Suspense fallback={<ChartSkeleton />}>
      <HeavyChart data={data} />
    </Suspense>
  );
}
```

### 2. Image Optimization

**Use modern formats:**
```html
<picture>
  <source srcset="image.webp" type="image/webp">
  <source srcset="image.avif" type="image/avif">
  <img src="image.jpg" alt="Description" loading="lazy">
</picture>
```

**Optimize with Vite:**
```javascript
// vite.config.js
import imagemin from 'vite-plugin-imagemin';

export default {
  plugins: [
    imagemin({
      gifsicle: { optimizationLevel: 7 },
      optipng: { optimizationLevel: 7 },
      mozjpeg: { quality: 80 },
      webp: { quality: 80 },
    }),
  ],
};
```

### 3. Caching Strategy

**Service Worker (optional):**
```javascript
// sw.js
const CACHE_NAME = 'zanaty-v1';
const urlsToCache = [
  '/',
  '/static/js/bundle.js',
  '/static/css/main.css',
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then((cache) => cache.addAll(urlsToCache))
  );
});

self.addEventListener('fetch', (event) => {
  event.respondWith(
    caches.match(event.request)
      .then((response) => response || fetch(event.request))
  );
});
```

**React Query for data caching:**
```javascript
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 5 * 60 * 1000, // 5 minutes
      cacheTime: 10 * 60 * 1000, // 10 minutes
      refetchOnWindowFocus: false,
    },
  },
});

function App() {
  return (
    <QueryClientProvider client={queryClient}>
      {/* ... */}
    </QueryClientProvider>
  );
}
```

### 4. Bundle Optimization

**Vite build config:**
```javascript
// vite.config.js
export default {
  build: {
    rollupOptions: {
      output: {
        manualChunks: {
          'react-vendor': ['react', 'react-dom', 'react-router-dom'],
          'ui-vendor': ['lucide-react', 'recharts'],
          'utils': ['axios', 'date-fns'],
        },
      },
    },
    chunkSizeWarningLimit: 1000,
    minify: 'terser',
    terserOptions: {
      compress: {
        drop_console: true,
        drop_debugger: true,
      },
    },
  },
};
```

### 5. Virtual Scrolling

**For large lists:**
```javascript
import { FixedSizeList } from 'react-window';

function LargeList({ items }) {
  const Row = ({ index, style }) => (
    <div style={style}>{items[index].name}</div>
  );

  return (
    <FixedSizeList
      height={600}
      itemCount={items.length}
      itemSize={50}
      width="100%"
    >
      {Row}
    </FixedSizeList>
  );
}
```

---

## Backend Optimization

### 1. Database Indexing

```javascript
// Add indexes to frequently queried fields
db.businesses.createIndex({ status: 1, type: 1 });
db.businesses.createIndex({ 'address.city': 1 });
db.businesses.createIndex({ averageRating: -1 });
db.listings.createIndex({ businessId: 1 });
db.listings.createIndex({ type: 1, isActive: 1 });
db.orders.createIndex({ customer: 1, createdAt: -1 });
db.users.createIndex({ email: 1 }, { unique: true });

// Text search indexes
db.businesses.createIndex({
  name: 'text',
  description: 'text',
  tags: 'text',
});
```

### 2. Query Optimization

**Use lean() for read-only:**
```javascript
// Before
const businesses = await Business.find({ status: 'active' });

// After (50% faster)
const businesses = await Business.find({ status: 'active' }).lean();
```

**Select only needed fields:**
```javascript
// Before
const users = await User.find();

// After (70% faster)
const users = await User.find().select('name email role');
```

**Use aggregation pipelines:**
```javascript
// Complex queries
const stats = await Order.aggregate([
  { $match: { business: businessId } },
  { $group: {
      _id: null,
      total: { $sum: '$total' },
      count: { $sum: 1 },
      avgOrder: { $avg: '$total' },
    }
  },
]);
```

### 3. Caching with Redis

**Setup:**
```javascript
const redis = require('redis');
const client = redis.createClient(process.env.REDIS_URL);

const cache = {
  async get(key) {
    const data = await client.get(key);
    return data ? JSON.parse(data) : null;
  },
  
  async set(key, value, ttl = 3600) {
    await client.setEx(key, ttl, JSON.stringify(value));
  },
  
  async del(key) {
    await client.del(key);
  },
};

module.exports = cache;
```

**Usage:**
```javascript
const cache = require('./utils/cache');

router.get('/businesses', async (req, res) => {
  const cacheKey = `businesses:${JSON.stringify(req.query)}`;
  
  // Check cache
  const cached = await cache.get(cacheKey);
  if (cached) return res.json(cached);
  
  // Fetch from DB
  const businesses = await Business.find(req.query).lean();
  
  // Cache for 5 minutes
  await cache.set(cacheKey, businesses, 300);
  
  res.json(businesses);
});
```

### 4. Rate Limiting

```javascript
const rateLimit = require('express-rate-limit');

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100,
  standardHeaders: true,
  legacyHeaders: false,
  handler: (req, res) => {
    res.status(429).json({
      success: false,
      error: 'Too many requests, please try again later.',
    });
  },
});

app.use('/api/', limiter);
```

### 5. Response Compression

```javascript
const compression = require('compression');

app.use(compression({
  level: 6,
  threshold: 1024, // Only compress responses > 1KB
  filter: (req, res) => {
    if (req.headers['x-no-compression']) return false;
    return compression.filter(req, res);
  },
}));
```

---

## Monitoring Setup

### 1. Application Performance Monitoring (APM)

**Sentry Integration:**
```javascript
// Frontend
import * as Sentry from '@sentry/react';

Sentry.init({
  dsn: process.env.VITE_SENTRY_DSN,
  environment: process.env.NODE_ENV,
  integrations: [
    new Sentry.BrowserTracing(),
    new Sentry.Replay(),
  ],
  tracesSampleRate: 0.1,
  replaysSessionSampleRate: 0.1,
  replaysOnErrorSampleRate: 1.0,
});

// Backend
const Sentry = require('@sentry/node');

Sentry.init({
  dsn: process.env.SENTRY_DSN,
  environment: process.env.NODE_ENV,
  tracesSampleRate: 0.1,
});

app.use(Sentry.Handlers.requestHandler());
app.use(Sentry.Handlers.errorHandler());
```

**New Relic Integration:**
```javascript
// newrelic.js
exports.config = {
  app_name: ['Zanaty Platform'],
  license_key: process.env.NEW_RELIC_LICENSE_KEY,
  logging: { level: 'info' },
  distributed_tracing: { enabled: true },
};

// server.js (first line)
require('newrelic');
```

### 2. Custom Performance Tracking

**Frontend:**
```javascript
// utils/performance.js
export const trackPageLoad = () => {
  if ('PerformanceObserver' in window) {
    const observer = new PerformanceObserver((list) => {
      list.getEntries().forEach((entry) => {
        console.log(`${entry.name}: ${entry.duration}ms`);
        // Send to analytics
      });
    });
    observer.observe({ entryTypes: ['navigation', 'paint', 'largest-contentful-paint'] });
  }
};

export const measureFunction = (fn, name) => {
  const start = performance.now();
  const result = fn();
  const duration = performance.now() - start;
  console.log(`${name}: ${duration.toFixed(2)}ms`);
  return result;
};
```

**Backend:**
```javascript
// middleware/performance.js
const morgan = require('morgan');

// Custom token for response time
morgan.token('response-time-ms', (req, res) => {
  return `${res.responseTime}ms`;
});

app.use(morgan(':method :url :status :response-time-ms'));

// Slow query detection
mongoose.set('debug', (collectionName, method, query, doc) => {
  const start = Date.now();
  return function() {
    const duration = Date.now() - start;
    if (duration > 100) {
      console.warn(`Slow query: ${collectionName}.${method} took ${duration}ms`);
    }
  };
});
```

### 3. Real User Monitoring (RUM)

```javascript
// Google Analytics 4
<script async src="https://www.googletagmanager.com/gtag/js?id=G-XXXXXXXXXX"></script>
<script>
  window.dataLayer = window.dataLayer || [];
  function gtag(){dataLayer.push(arguments);}
  gtag('js', new Date());
  gtag('config', 'G-XXXXXXXXXX');
</script>

// Custom tracking
export const trackEvent = (category, action, label, value) => {
  if (window.gtag) {
    window.gtag('event', action, {
      event_category: category,
      event_label: label,
      value: value,
    });
  }
};
```

---

## Performance Checklist

### Build Time
- [ ] Enable production mode
- [ ] Minify and compress assets
- [ ] Remove console.logs
- [ ] Tree-shake unused code
- [ ] Code split large bundles
- [ ] Optimize images (WebP/AVIF)
- [ ] Enable source maps for debugging

### Runtime
- [ ] Use React.memo for expensive components
- [ ] Implement virtual scrolling for long lists
- [ ] Debounce/throttle user inputs
- [ ] Lazy load below-the-fold content
- [ ] Prefetch critical resources
- [ ] Use Web Workers for heavy computations

### Network
- [ ] Enable HTTP/2
- [ ] Implement CDN for static assets
- [ ] Use compression (Gzip/Brotli)
- [ ] Cache API responses
- [ ] Batch API requests
- [ ] Use service workers (optional)

### Database
- [ ] Add indexes on queried fields
- [ ] Use connection pooling
- [ ] Implement query caching
- [ ] Monitor slow queries
- [ ] Regular database maintenance
- [ ] Use read replicas for scaling

---

## Tools & Resources

### Monitoring
- **Lighthouse**: Chrome DevTools
- **WebPageTest**: https://webpagetest.org
- **GTmetrix**: https://gtmetrix.com
- **New Relic**: https://newrelic.com
- **Sentry**: https://sentry.io
- **Datadog**: https://datadoghq.com

### Analysis
- **Webpack Bundle Analyzer**: Visualize bundle size
- **Chrome DevTools**: Performance tab
- **React DevTools Profiler**: Component rendering
- **MongoDB Compass**: Query performance

### Best Practices
- https://web.dev/performance
- https://developers.google.com/web/fundamentals/performance
- https://reactjs.org/docs/optimizing-performance.html
