# 🧪 Testing Guide — Zanaty Platform

Comprehensive testing strategy and guidelines.

---

## Testing Philosophy

We follow the **Testing Pyramid** approach:
- **70% Unit Tests** — Fast, focused tests for individual functions
- **20% Integration Tests** — Test interactions between components
- **10% E2E Tests** — Full user flow testing

---

## Setup

### Backend Testing (Jest + Supertest)

```bash
cd backend
npm install --save-dev jest supertest mongodb-memory-server
```

**jest.config.js:**
```javascript
module.exports = {
  testEnvironment: 'node',
  coveragePathIgnorePatterns: ['/node_modules/'],
  testMatch: ['**/__tests__/**/*.test.js'],
  setupFilesAfterEnv: ['<rootDir>/tests/setup.js'],
  collectCoverageFrom: [
    'src/**/*.js',
    '!src/**/*.test.js',
  ],
};
```

**tests/setup.js:**
```javascript
const mongoose = require('mongoose');
const { MongoMemoryServer } = require('mongodb-memory-server');

let mongoServer;

beforeAll(async () => {
  mongoServer = await MongoMemoryServer.create();
  await mongoose.connect(mongoServer.getUri());
});

afterAll(async () => {
  await mongoose.disconnect();
  await mongoServer.stop();
});

afterEach(async () => {
  const collections = mongoose.connection.collections;
  for (const key in collections) {
    await collections[key].deleteMany();
  }
});
```

### Frontend Testing (Vitest + React Testing Library)

```bash
cd frontend
npm install --save-dev vitest @testing-library/react @testing-library/jest-dom @testing-library/user-event jsdom
```

**vitest.config.js:**
```javascript
import { defineConfig } from 'vitest/config';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  test: {
    globals: true,
    environment: 'jsdom',
    setupFiles: './src/tests/setup.js',
    coverage: {
      reporter: ['text', 'json', 'html'],
      exclude: ['node_modules/', 'src/tests/'],
    },
  },
});
```

**src/tests/setup.js:**
```javascript
import '@testing-library/jest-dom';
import { cleanup } from '@testing-library/react';
import { afterEach } from 'vitest';

afterEach(() => {
  cleanup();
});
```

---

## Backend Testing Examples

### Unit Tests — Models

**tests/models/User.test.js:**
```javascript
const User = require('../../src/models/User');

describe('User Model', () => {
  describe('Validation', () => {
    it('should require email', async () => {
      const user = new User({ name: 'Test', password: 'Password123' });
      await expect(user.validate()).rejects.toThrow();
    });

    it('should hash password before save', async () => {
      const user = new User({
        name: 'Test User',
        email: 'test@example.com',
        password: 'Password123',
        role: 'customer',
      });
      await user.save();
      expect(user.password).not.toBe('Password123');
      expect(user.password).toMatch(/^\$2[aby]\$/);
    });

    it('should validate email format', async () => {
      const user = new User({
        name: 'Test',
        email: 'invalid-email',
        password: 'Password123',
      });
      await expect(user.validate()).rejects.toThrow();
    });
  });

  describe('Methods', () => {
    it('should compare passwords correctly', async () => {
      const user = new User({
        name: 'Test User',
        email: 'test@example.com',
        password: 'Password123',
        role: 'customer',
      });
      await user.save();

      const isMatch = await user.comparePassword('Password123');
      expect(isMatch).toBe(true);

      const isNotMatch = await user.comparePassword('WrongPassword');
      expect(isNotMatch).toBe(false);
    });

    it('should return safe object without password', () => {
      const user = new User({
        name: 'Test User',
        email: 'test@example.com',
        password: 'Password123',
        role: 'customer',
      });
      const safe = user.toSafeObject();
      expect(safe.password).toBeUndefined();
      expect(safe.email).toBe('test@example.com');
    });
  });
});
```

### Integration Tests — API Endpoints

**tests/routes/auth.test.js:**
```javascript
const request = require('supertest');
const app = require('../../server');
const User = require('../../src/models/User');

describe('Auth Routes', () => {
  describe('POST /api/auth/register', () => {
    it('should register a new user', async () => {
      const res = await request(app)
        .post('/api/auth/register')
        .send({
          name: 'Test User',
          email: 'test@example.com',
          password: 'Password123',
          role: 'customer',
        });

      expect(res.status).toBe(201);
      expect(res.body.success).toBe(true);
      expect(res.body.data).toHaveProperty('token');
      expect(res.body.data.email).toBe('test@example.com');
    });

    it('should not register with duplicate email', async () => {
      await User.create({
        name: 'Existing',
        email: 'test@example.com',
        password: 'Password123',
        role: 'customer',
      });

      const res = await request(app)
        .post('/api/auth/register')
        .send({
          name: 'Test User',
          email: 'test@example.com',
          password: 'Password123',
          role: 'customer',
        });

      expect(res.status).toBe(409);
      expect(res.body.success).toBe(false);
    });

    it('should validate required fields', async () => {
      const res = await request(app)
        .post('/api/auth/register')
        .send({ email: 'test@example.com' });

      expect(res.status).toBe(400);
      expect(res.body.success).toBe(false);
    });
  });

  describe('POST /api/auth/login', () => {
    beforeEach(async () => {
      await User.create({
        name: 'Test User',
        email: 'test@example.com',
        password: 'Password123',
        role: 'customer',
      });
    });

    it('should login with correct credentials', async () => {
      const res = await request(app)
        .post('/api/auth/login')
        .send({
          email: 'test@example.com',
          password: 'Password123',
        });

      expect(res.status).toBe(200);
      expect(res.body.success).toBe(true);
      expect(res.body.data).toHaveProperty('token');
    });

    it('should not login with wrong password', async () => {
      const res = await request(app)
        .post('/api/auth/login')
        .send({
          email: 'test@example.com',
          password: 'WrongPassword',
        });

      expect(res.status).toBe(401);
      expect(res.body.success).toBe(false);
    });
  });
});
```

---

## Frontend Testing Examples

### Component Tests

**src/components/common/__tests__/Button.test.jsx:**
```javascript
import { render, screen, fireEvent } from '@testing-library/react';
import { describe, it, expect, vi } from 'vitest';
import { Button } from '../UI';

describe('Button', () => {
  it('renders correctly', () => {
    render(<Button>Click me</Button>);
    expect(screen.getByText('Click me')).toBeInTheDocument();
  });

  it('calls onClick when clicked', () => {
    const handleClick = vi.fn();
    render(<Button onClick={handleClick}>Click me</Button>);
    
    fireEvent.click(screen.getByText('Click me'));
    expect(handleClick).toHaveBeenCalledTimes(1);
  });

  it('shows loading state', () => {
    render(<Button loading>Submit</Button>);
    expect(screen.getByRole('button')).toBeDisabled();
  });

  it('applies variant styles', () => {
    render(<Button variant="primary">Primary</Button>);
    const button = screen.getByRole('button');
    expect(button).toHaveClass('btn-primary');
  });
});
```

### Hook Tests

**src/hooks/__tests__/useDebounce.test.js:**
```javascript
import { renderHook, act, waitFor } from '@testing-library/react';
import { describe, it, expect, vi } from 'vitest';
import { useDebounce } from '../index';

describe('useDebounce', () => {
  it('should debounce value changes', async () => {
    const { result, rerender } = renderHook(
      ({ value, delay }) => useDebounce(value, delay),
      { initialProps: { value: 'initial', delay: 500 } }
    );

    expect(result.current).toBe('initial');

    // Update value
    rerender({ value: 'updated', delay: 500 });
    expect(result.current).toBe('initial'); // Still old value

    // Wait for debounce
    await waitFor(() => expect(result.current).toBe('updated'), { timeout: 600 });
  });
});
```

### Integration Tests

**src/pages/__tests__/Login.test.jsx:**
```javascript
import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import { BrowserRouter } from 'react-router-dom';
import { AuthProvider } from '../../contexts/AuthContext';
import Login from '../auth/Login';
import { vi } from 'vitest';

vi.mock('../../services/api', () => ({
  authAPI: {
    login: vi.fn(() => Promise.resolve({
      data: {
        data: {
          token: 'fake-token',
          user: { name: 'Test User', email: 'test@example.com' }
        }
      }
    }))
  }
}));

describe('Login Page', () => {
  const renderLogin = () => {
    return render(
      <BrowserRouter>
        <AuthProvider>
          <Login />
        </AuthProvider>
      </BrowserRouter>
    );
  };

  it('renders login form', () => {
    renderLogin();
    expect(screen.getByPlaceholderText(/email/i)).toBeInTheDocument();
    expect(screen.getByPlaceholderText(/password/i)).toBeInTheDocument();
  });

  it('submits form with credentials', async () => {
    renderLogin();
    
    fireEvent.change(screen.getByPlaceholderText(/email/i), {
      target: { value: 'test@example.com' }
    });
    fireEvent.change(screen.getByPlaceholderText(/password/i), {
      target: { value: 'Password123' }
    });
    
    fireEvent.click(screen.getByRole('button', { name: /login/i }));
    
    await waitFor(() => {
      expect(window.location.pathname).toBe('/dashboard');
    });
  });
});
```

---

## E2E Testing with Playwright

### Setup
```bash
npm install --save-dev @playwright/test
npx playwright install
```

**playwright.config.js:**
```javascript
module.exports = {
  testDir: './e2e',
  use: {
    baseURL: 'http://localhost:5173',
    screenshot: 'only-on-failure',
    video: 'retain-on-failure',
  },
  webServer: {
    command: 'npm run dev',
    port: 5173,
    reuseExistingServer: !process.env.CI,
  },
};
```

**e2e/auth.spec.js:**
```javascript
const { test, expect } = require('@playwright/test');

test.describe('Authentication Flow', () => {
  test('complete registration and login', async ({ page }) => {
    // Register
    await page.goto('/register');
    await page.fill('input[placeholder*="Name"]', 'Test User');
    await page.fill('input[type="email"]', 'test@example.com');
    await page.fill('input[type="password"]', 'Password123');
    await page.click('button:has-text("Register")');
    
    // Should redirect to dashboard
    await expect(page).toHaveURL('/dashboard');
    await expect(page.locator('text=Welcome')).toBeVisible();
    
    // Logout
    await page.click('button:has-text("Logout")');
    
    // Login
    await page.goto('/login');
    await page.fill('input[type="email"]', 'test@example.com');
    await page.fill('input[type="password"]', 'Password123');
    await page.click('button:has-text("Login")');
    
    await expect(page).toHaveURL('/dashboard');
  });
});
```

---

## Running Tests

```bash
# Backend
cd backend
npm test                 # Run all tests
npm test -- --watch      # Watch mode
npm test -- --coverage   # Coverage report

# Frontend
cd frontend
npm test                 # Run all tests
npm test -- --watch      # Watch mode
npm test -- --coverage   # Coverage report

# E2E
npx playwright test              # Run all E2E tests
npx playwright test --ui         # Interactive mode
npx playwright test --debug      # Debug mode
```

---

## CI/CD Integration

Tests run automatically on:
- Every pull request
- Push to main/develop branches
- Before deployment

See `.github/workflows/ci-cd.yml` for configuration.

---

## Coverage Goals

- **Backend**: Minimum 80% coverage
- **Frontend**: Minimum 70% coverage
- **Critical paths**: 100% coverage

**Critical paths include:**
- Authentication flow
- Order placement
- Payment processing
- Admin functions

---

## Best Practices

1. **Write tests first** (TDD approach)
2. **Test behavior, not implementation**
3. **Use meaningful test descriptions**
4. **Keep tests independent**
5. **Mock external dependencies**
6. **Test edge cases and error states**
7. **Maintain test suite performance**

---

## Debugging Tests

```bash
# Backend
node --inspect-brk node_modules/.bin/jest --runInBand

# Frontend
npm test -- --reporter=verbose

# E2E
npx playwright test --debug
npx playwright codegen  # Generate test code
```

---

## Resources

- Jest: https://jestjs.io/
- Vitest: https://vitest.dev/
- React Testing Library: https://testing-library.com/react
- Playwright: https://playwright.dev/
