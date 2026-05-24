# 🚀 Zanaty Platform

**A Production-Ready Multi-Purpose Marketplace for Education, Restaurants & Shops**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Node](https://img.shields.io/badge/node-%3E%3D18.0.0-brightgreen.svg)](https://nodejs.org/)
[![React](https://img.shields.io/badge/react-18.2.0-61dafb.svg)](https://reactjs.org/)
[![MongoDB](https://img.shields.io/badge/mongodb-7.0-green.svg)](https://mongodb.com/)

> A modern, scalable SaaS platform connecting teachers, restaurants, and shops with customers in a unified marketplace.

---

## 📋 Table of Contents

- [Features](#-features)
- [Quick Start](#-quick-start)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Database Schema](#-database-schema)
- [API Reference](#-api-reference)
- [User Roles](#-user-roles)
- [Deployment](#-deployment)
- [Documentation](#-documentation)
- [Contributing](#-contributing)
- [License](#-license)

---

## ✨ Features

### 🎯 Core Functionality
- **Multi-Tenant Marketplace** — Support for 3 business types (Education, Restaurants, Shops)
- **Role-Based Access Control** — 5 distinct user roles with granular permissions
- **Business Profiles** — Rich profiles with type-specific attributes
- **Listing Management** — Create courses, menu items, and products
- **Order System** — Complete order lifecycle with 7 status stages
- **Reviews & Ratings** — 5-star rating system with verified purchases
- **Advanced Search** — Full-text search with filters and sorting
- **Admin Dashboard** — Platform oversight with analytics and management

### 🔒 Security
- JWT token authentication with secure storage
- Bcrypt password hashing (cost factor: 12)
- Rate limiting (100 requests/15min global, 10 login attempts)
- Input validation and sanitization
- XSS and NoSQL injection prevention
- Security headers with Helmet
- CORS whitelisting
- Account blocking system

### 🎨 User Experience
- Modern glassmorphism design
- Responsive mobile-first layout
- Arabic RTL support
- Dark mode dashboards
- Custom animations and transitions
- Toast notifications
- Loading and error states
- Empty state designs

### 📊 Analytics
- Business performance metrics
- Revenue tracking and charts
- Order analytics
- Rating aggregations
- Monthly trend analysis
- Customer insights

---

## 🚀 Quick Start

### Prerequisites
- Node.js 18+ 
- MongoDB 7.0+ (or MongoDB Atlas account)
- npm 9+

### Automated Setup

```bash
# Clone the repository
git clone https://github.com/your-username/zanaty-platform.git
cd zanaty-platform

# Run automated setup script
./setup.sh
```

The script will:
1. Install all dependencies
2. Create environment files
3. Offer to configure MongoDB
4. Seed demo data (optional)
5. Initialize Git (optional)

### Manual Setup

```bash
# Backend setup
cd backend
npm install
cp .env.example .env
# Edit .env with your MongoDB URI and JWT secret
npm run seed  # Optional: create demo accounts

# Frontend setup
cd ../frontend
npm install

# Start development servers
# Terminal 1:
cd backend && npm run dev    # http://localhost:5000

# Terminal 2:
cd frontend && npm run dev   # http://localhost:5173
```

### Demo Accounts

After seeding, use these credentials:

| Role | Email | Password |
|------|-------|----------|
| Admin | admin@zanaty.com | Admin@1234 |
| Teacher | sara@teacher.com | Teacher@123 |
| Restaurant Owner | rest@zanaty.com | Owner@1234 |
| Shop Owner | shop@zanaty.com | Owner@1234 |
| Customer | customer@zanaty.com | Customer@123 |

---

## 🛠️ Tech Stack

### Frontend
- **React 18.2** — Modern UI library
- **Vite 5.0** — Lightning-fast build tool
- **Tailwind CSS 3.4** — Utility-first styling
- **React Router 6** — Client-side routing
- **Recharts** — Data visualization
- **Lucide React** — Icon library
- **Axios** — HTTP client

### Backend
- **Node.js 18+** — JavaScript runtime
- **Express 4.18** — Web framework
- **MongoDB 7.0** — NoSQL database
- **Mongoose 8.0** — MongoDB ODM
- **JWT** — Token-based authentication
- **Bcrypt** — Password hashing
- **Helmet** — Security headers
- **express-rate-limit** — Rate limiting

### DevOps
- **Docker** — Containerization
- **Docker Compose** — Multi-container orchestration
- **GitHub Actions** — CI/CD pipeline
- **ESLint & Prettier** — Code quality

---

## 📁 Project Structure

```
zanaty-platform/
├── backend/                 # Node.js + Express API
│   ├── src/
│   │   ├── models/         # Mongoose schemas
│   │   ├── controllers/    # Business logic
│   │   ├── routes/         # API endpoints
│   │   ├── middleware/     # Express middleware
│   │   └── utils/          # Helper functions
│   ├── server.js           # Entry point
│   └── package.json
│
├── frontend/               # React + Vite app
│   ├── src/
│   │   ├── pages/         # Page components
│   │   ├── components/    # Reusable components
│   │   ├── contexts/      # State management
│   │   ├── services/      # API services
│   │   ├── hooks/         # Custom React hooks
│   │   └── index.css      # Global styles
│   ├── index.html
│   ├── vite.config.js
│   └── package.json
│
├── docs/                   # Documentation
│   ├── QUICKSTART.md
│   ├── API.md
│   ├── DEPLOYMENT.md
│   └── ...
│
├── docker-compose.yml      # Multi-container setup
├── .github/workflows/      # CI/CD pipelines
└── README.md              # This file
```

---

## 🗄️ Database Schema

### Collections

**Users** — Authentication and profiles
```javascript
{
  name, email, password (hashed),
  role: customer|teacher|restaurant_owner|shop_owner|admin,
  phone, avatar, isActive, isBlocked
}
```

**Businesses** — Business profiles
```javascript
{
  owner, type: education|restaurant|shop,
  name, description, contactInfo, address,
  educationDetails / restaurantDetails / shopDetails,
  averageRating, totalReviews, status
}
```

**Listings** — Products/Courses/Menu Items
```javascript
{
  business, type: course|session|menu_item|product,
  title, description, price, images,
  courseDetails / menuItemDetails / productDetails,
  averageRating, totalSales, isActive
}
```

**Orders** — Transaction records
```javascript
{
  customer, business, items[],
  subtotal, total, status, paymentStatus,
  deliveryAddress, statusHistory[]
}
```

**Reviews** — Ratings and feedback
```javascript
{
  reviewer, business, listing, order,
  rating, title, comment, isVerifiedPurchase
}
```

---

## 🔌 API Reference

### Base URL
```
http://localhost:5000/api
```

### Key Endpoints

**Authentication**
- `POST /auth/register` — Create account
- `POST /auth/login` — Login (rate limited)
- `GET /auth/me` — Get current user

**Businesses**
- `GET /businesses` — List with filters
- `POST /businesses` — Create business
- `GET /businesses/:id` — Get details

**Orders**
- `POST /orders` — Place order
- `GET /orders/my` — Order history
- `PATCH /orders/:id/status` — Update status

**Complete API documentation:** [API.md](./API.md)

---

## 👥 User Roles

- **Customer** — Browse, order, review
- **Business Owners** — Manage profile and listings
- **Admin** — Platform oversight and management

---

## 🚀 Deployment

### Quick Deploy

**Railway** (Easiest)
```bash
# Connect GitHub → Railway auto-deploys
```

**Docker**
```bash
docker-compose up -d
```

**Complete deployment guide:** [DEPLOYMENT.md](./DEPLOYMENT.md)

---

## 📚 Documentation

| Document | Description |
|----------|-------------|
| [QUICKSTART.md](./QUICKSTART.md) | 5-minute guide |
| [API.md](./API.md) | API reference |
| [DEPLOYMENT.md](./DEPLOYMENT.md) | Deployment guide |
| [TESTING.md](./TESTING.md) | Testing guide |
| [SECURITY.md](./SECURITY.md) | Security practices |
| [PERFORMANCE.md](./PERFORMANCE.md) | Optimization |
| [CONTRIBUTING.md](./CONTRIBUTING.md) | Contribution guide |
| [SHOWCASE.md](./SHOWCASE.md) | Feature showcase |

---

## 📊 Project Statistics

- **Lines of Code:** 15,000+
- **Files:** 80+
- **API Endpoints:** 30+
- **Frontend Pages:** 20+
- **Components:** 50+
- **User Roles:** 5

---

## 🗺️ Roadmap

- ✅ **Phase 1:** Core marketplace (COMPLETE)
- 🚧 **Phase 2:** Payment integration, notifications
- 📅 **Phase 3:** Live chat, video calls
- 🔮 **Phase 4:** AI recommendations, mobile apps

---

## 🤝 Contributing

We welcome contributions! See [CONTRIBUTING.md](./CONTRIBUTING.md).

---

## 📄 License

MIT License — Free for personal and commercial use.

---

## 📞 Support

- 📖 **Docs:** See all `.md` files
- 🐛 **Issues:** [GitHub Issues](https://github.com/your-username/zanaty-platform/issues)
- ✉️ **Email:** support@zanaty.com

---

<div align="center">

**Built with ❤️ for the MENA region**

[Documentation](./docs) • [Issues](https://github.com/your-username/zanaty-platform/issues) • [License](./LICENSE)

⭐ Star this project if you find it useful!

</div>
