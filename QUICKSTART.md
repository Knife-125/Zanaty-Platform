# 🚀 Quick Start Guide — Zanaty Platform

Get up and running in 5 minutes!

---

## Prerequisites

- Node.js 18+ installed
- MongoDB running locally OR MongoDB Atlas account
- Git installed

---

## Step 1: Clone & Setup

```bash
# Navigate to the project
cd zanaty-platform

# Backend setup
cd backend
npm install
cp .env.example .env
# Edit .env with your MongoDB connection string

# Frontend setup
cd ../frontend
npm install
```

---

## Step 2: Configure Environment

**Backend (.env):**
```env
MONGODB_URI=mongodb://localhost:27017/zanaty_platform
JWT_SECRET=your_super_secret_key_at_least_32_characters_long
FRONTEND_URL=http://localhost:5173
PORT=5000
NODE_ENV=development
```

**Frontend (.env):**
```env
VITE_API_URL=/api
```

---

## Step 3: Seed Database (Optional)

```bash
cd backend
npm run seed
```

**Demo Accounts Created:**
| Role | Email | Password |
|------|-------|----------|
| Admin | admin@zanaty.com | Admin@1234 |
| Teacher | sara@teacher.com | Teacher@123 |
| Restaurant | rest@zanaty.com | Owner@1234 |
| Shop | shop@zanaty.com | Owner@1234 |
| Customer | customer@zanaty.com | Customer@123 |

---

## Step 4: Start Development Servers

**Terminal 1 — Backend:**
```bash
cd backend
npm run dev
```
✅ Backend running at http://localhost:5000

**Terminal 2 — Frontend:**
```bash
cd frontend
npm run dev
```
✅ Frontend running at http://localhost:5173

---

## Step 5: Open in Browser

Navigate to: **http://localhost:5173**

### First Steps:

1. **Register** a new account or **login** with demo accounts
2. **Browse** Education, Restaurants, or Shops
3. **Create** a business profile (if owner/teacher)
4. **Add** listings/products
5. **Place** an order as a customer
6. **Access** admin panel (admin@zanaty.com)

---

## Common Commands

```bash
# Backend
npm run dev          # Development server with auto-reload
npm start            # Production server
npm run seed         # Seed database with demo data

# Frontend
npm run dev          # Development server
npm run build        # Production build
npm run preview      # Preview production build
npm run lint         # Run ESLint
npm run format       # Format with Prettier

# Both
npm install          # Install dependencies
npm audit            # Check for vulnerabilities
npm outdated         # Check for outdated packages
```

---

## Using Docker (Alternative)

```bash
# Start all services
docker-compose up

# Stop all services
docker-compose down

# View logs
docker-compose logs -f

# Rebuild images
docker-compose up --build
```

Access at: http://localhost:5173

---

## Project Structure

```
zanaty-platform/
├── backend/              # Node.js + Express API
│   ├── src/
│   │   ├── models/      # Mongoose schemas
│   │   ├── controllers/ # Business logic
│   │   ├── routes/      # API endpoints
│   │   └── middleware/  # Express middleware
│   └── server.js        # Entry point
│
└── frontend/            # React + Vite app
    └── src/
        ├── pages/       # Page components
        ├── components/  # Reusable components
        ├── contexts/    # React Context providers
        ├── services/    # API services
        └── hooks/       # Custom hooks
```

---

## Key Features

✅ **Multi-tenant marketplace** (Education, Restaurants, Shops)  
✅ **Role-based access** (Customer, Owner, Admin)  
✅ **Business profiles** with approval workflow  
✅ **Product/course listings** management  
✅ **Order system** with tracking  
✅ **Reviews & ratings**  
✅ **Advanced search** & filtering  
✅ **Admin dashboard** with analytics  
✅ **Responsive design** with Arabic support  
✅ **JWT authentication** & authorization  
✅ **Rate limiting** & security headers  

---

## API Endpoints

Base URL: `http://localhost:5000/api`

**Public:**
- `GET /businesses` — List businesses
- `GET /businesses/:id` — Business details
- `GET /listings` — List listings
- `GET /search?q=term` — Global search

**Auth Required:**
- `POST /auth/login` — Login
- `POST /auth/register` — Register
- `GET /auth/me` — Current user
- `POST /orders` — Place order
- `GET /orders/my` — My orders
- `POST /reviews` — Create review

**Admin Only:**
- `GET /admin/stats` — Dashboard stats
- `GET /admin/users` — Manage users
- `GET /admin/businesses` — Manage businesses
- `PATCH /admin/businesses/:id/status` — Approve/reject

Full API documentation: [API.md](./API.md)

---

## Troubleshooting

### Backend won't start
```bash
# Check MongoDB is running
mongosh

# Check port availability
lsof -i :5000

# Clear node_modules and reinstall
rm -rf node_modules package-lock.json
npm install
```

### Frontend won't start
```bash
# Check port availability
lsof -i :5173

# Clear cache
rm -rf node_modules/.vite
npm run dev
```

### Database connection error
- Verify MongoDB is running
- Check `MONGODB_URI` in `.env`
- Use MongoDB Atlas if local MongoDB fails

### CORS errors
- Ensure `FRONTEND_URL` in backend `.env` matches frontend URL
- Check CORS configuration in `server.js`

---

## Next Steps

1. **Explore** the codebase
2. **Read** full documentation:
   - [README.md](./README.md) — Complete overview
   - [API.md](./API.md) — API reference
   - [DEPLOYMENT.md](./DEPLOYMENT.md) — Deployment guides
   - [TESTING.md](./TESTING.md) — Testing strategies
   - [SECURITY.md](./SECURITY.md) — Security practices
   - [PERFORMANCE.md](./PERFORMANCE.md) — Optimization tips
3. **Customize** for your use case
4. **Deploy** to production
5. **Contribute** back to the project

---

## Getting Help

- 📖 **Documentation**: Check all `.md` files in root
- 🐛 **Issues**: GitHub Issues
- 💬 **Questions**: GitHub Discussions
- ✉️ **Email**: support@zanaty.com

---

## License

MIT License — Free to use and modify for personal and commercial projects.

---

**Happy Coding! 🎉**
