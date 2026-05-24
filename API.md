# 📚 Zanaty Platform — API Documentation

Complete reference for all REST API endpoints.

**Base URL:** `http://localhost:5000/api`

**Content-Type:** `application/json`

---

## Authentication

### Register
```http
POST /auth/register

{
  "name": "string (2-50 chars)",
  "email": "string (valid email, unique)",
  "password": "string (min 8, uppercase, lowercase, number)",
  "role": "enum: customer|teacher|restaurant_owner|shop_owner"
}

Response 201:
{
  "success": true,
  "data": {
    "_id": "user_id",
    "name": "Name",
    "email": "email@example.com",
    "role": "customer",
    "token": "jwt_token_here"
  }
}

Errors:
400: Validation failed
409: Email already registered
```

### Login
```http
POST /auth/login

{
  "email": "email@example.com",
  "password": "password123"
}

Response 200:
{
  "success": true,
  "data": {
    "_id": "user_id",
    "name": "Name",
    "email": "email@example.com",
    "role": "customer",
    "token": "jwt_token_here"
  }
}

Errors:
401: Invalid credentials
429: Too many login attempts
```

### Get Current User
```http
GET /auth/me
Authorization: Bearer {token}

Response 200:
{
  "success": true,
  "data": {
    "_id": "user_id",
    "name": "Name",
    "email": "email@example.com",
    "role": "customer",
    "phone": "+966...",
    "avatar": "url",
    "isActive": true,
    "isBlocked": false
  }
}

Errors:
401: No token provided
401: Invalid/expired token
```

### Change Password
```http
PUT /auth/change-password
Authorization: Bearer {token}

{
  "currentPassword": "old_password",
  "newPassword": "new_password_with_uppercase_lowercase_number"
}

Response 200:
{
  "success": true,
  "message": "Password changed successfully"
}

Errors:
400: Validation failed
401: Current password incorrect
```

---

## Businesses

### List All Businesses
```http
GET /businesses?type=education&city=Riyadh&minRating=4&sort=rating&page=1&limit=20

Query Parameters:
- type: enum (education|restaurant|shop) — optional
- city: string — optional
- minRating: number (1-5) — optional
- sort: enum (newest|rating|popular) — optional
- search: string — optional
- page: number (default: 1)
- limit: number (default: 20, max: 100)

Response 200:
{
  "success": true,
  "data": [
    {
      "_id": "business_id",
      "name": "Business Name",
      "type": "education",
      "description": "...",
      "owner": { "_id", "name" },
      "averageRating": 4.7,
      "totalReviews": 25,
      "address": { "city": "Riyadh", "country": "Saudi Arabia" },
      "isVerified": true,
      "logo": "image_url"
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 20,
    "total": 150,
    "pages": 8
  }
}
```

### Get Single Business
```http
GET /businesses/{businessId}

Response 200:
{
  "success": true,
  "data": {
    "_id": "business_id",
    "name": "Business Name",
    "type": "education",
    "description": "...",
    "owner": { "_id": "user_id", "name": "Owner Name" },
    "contactEmail": "contact@example.com",
    "contactPhone": "+966...",
    "website": "https://...",
    "address": { "city": "Riyadh", "country": "Saudi Arabia" },
    "averageRating": 4.7,
    "totalReviews": 25,
    "totalOrders": 100,
    "isVerified": true,
    "listings": [
      {
        "_id": "listing_id",
        "title": "Course Title",
        "price": 299,
        "averageRating": 4.8
      }
    ],
    "reviews": [
      {
        "_id": "review_id",
        "reviewer": { "name": "John" },
        "rating": 5,
        "comment": "Great service!"
      }
    ]
  }
}

Errors:
404: Business not found
```

### Create Business
```http
POST /businesses
Authorization: Bearer {token} (teacher, restaurant_owner, shop_owner)

{
  "name": "Business Name",
  "description": "Detailed description",
  "type": "education|restaurant|shop",
  "contactEmail": "email@example.com",
  "contactPhone": "+966...",
  "website": "https://example.com",
  "address": {
    "city": "Riyadh",
    "country": "Saudi Arabia"
  },
  "tags": ["tag1", "tag2"],
  "educationDetails": {
    "subjects": ["Math", "Physics"],
    "teachingMode": "online|offline|hybrid",
    "yearsOfExperience": 5
  }
  // OR restaurantDetails, shopDetails
}

Response 201:
{
  "success": true,
  "data": { ...business object... },
  "message": "Business created. Pending admin approval."
}

Errors:
400: Validation failed
401: Not authorized
403: User role cannot create business
```

### Update Business
```http
PUT /businesses/{businessId}
Authorization: Bearer {token} (owner)

{ ...updatable fields... }

Response 200:
{
  "success": true,
  "data": { ...updated business... }
}

Errors:
400: Validation failed
401: Unauthorized
403: Forbidden (not owner)
404: Business not found
```

### Get My Businesses
```http
GET /businesses/my
Authorization: Bearer {token}

Response 200:
{
  "success": true,
  "data": [
    { ...business objects... }
  ]
}
```

### Business Statistics
```http
GET /businesses/stats
Authorization: Bearer {token}

Response 200:
{
  "success": true,
  "data": {
    "totalListings": 25,
    "totalOrders": 150,
    "totalRevenue": 45000,
    "averageRating": 4.7,
    "monthlyData": [
      { month: 1, orders: 12, revenue: 3500 },
      ...
    ]
  }
}
```

---

## Listings

### List All Listings
```http
GET /listings?businessId={id}&type=course&page=1&limit=20

Query Parameters:
- businessId: string — optional
- type: enum (course|session|menu_item|product) — optional
- page: number (default: 1)
- limit: number (default: 20)

Response 200:
{
  "success": true,
  "data": [
    {
      "_id": "listing_id",
      "title": "Course Title",
      "description": "...",
      "price": 299,
      "type": "course",
      "business": { "_id", "name" },
      "averageRating": 4.8,
      "totalReviews": 10,
      "images": ["url1", "url2"]
    }
  ],
  "pagination": { ...}
}
```

### Get Single Listing
```http
GET /listings/{listingId}

Response 200:
{
  "success": true,
  "data": {
    "_id": "listing_id",
    "title": "Course Title",
    "description": "...",
    "price": 299,
    "type": "course",
    "business": { ...business... },
    "courseDetails": {
      "duration": "4 weeks",
      "level": "beginner",
      "language": "Arabic",
      "maxStudents": 30,
      "syllabus": "..."
    },
    "averageRating": 4.8,
    "totalReviews": 10,
    "totalSales": 25
  }
}
```

### Create Listing
```http
POST /listings
Authorization: Bearer {token} (teacher, restaurant_owner, shop_owner)

{
  "businessId": "business_id",
  "title": "Course Title",
  "description": "Description",
  "price": 299,
  "type": "course|session|menu_item|product",
  "images": ["url1", "url2"],
  "courseDetails": {
    "duration": "4 weeks",
    "level": "beginner",
    "language": "Arabic",
    "maxStudents": 30,
    "syllabus": "..."
  }
  // OR menuItemDetails, productDetails
}

Response 201:
{
  "success": true,
  "data": { ...listing... }
}

Errors:
400: Validation failed
401: Unauthorized
404: Business not found
```

### Update Listing
```http
PUT /listings/{listingId}
Authorization: Bearer {token} (owner)

{ ...updatable fields... }

Response 200:
{
  "success": true,
  "data": { ...updated listing... }
}
```

### Delete Listing
```http
DELETE /listings/{listingId}
Authorization: Bearer {token} (owner)

Response 200:
{
  "success": true,
  "message": "Listing deleted"
}
```

### Get My Listings
```http
GET /listings/my
Authorization: Bearer {token}

Response 200:
{
  "success": true,
  "data": [ ...my listings... ]
}
```

---

## Orders

### Place Order
```http
POST /orders
Authorization: Bearer {token}

{
  "businessId": "business_id",
  "items": [
    {
      "listing": "listing_id",
      "title": "Item Title",
      "price": 299,
      "quantity": 1,
      "notes": "Special requests"
    }
  ],
  "subtotal": 299,
  "total": 299,
  "orderType": "online|delivery",
  "deliveryAddress": {
    "street": "123 Main St",
    "city": "Riyadh",
    "country": "Saudi Arabia"
  }
}

Response 201:
{
  "success": true,
  "data": {
    "_id": "order_id",
    "customer": { "_id", "name" },
    "business": { "_id", "name" },
    "items": [...],
    "total": 299,
    "status": "pending",
    "paymentStatus": "pending"
  }
}
```

### Get My Orders
```http
GET /orders/my
Authorization: Bearer {token}

Response 200:
{
  "success": true,
  "data": [ ...orders... ]
}
```

### Get Order Details
```http
GET /orders/{orderId}
Authorization: Bearer {token}

Response 200:
{
  "success": true,
  "data": {
    "_id": "order_id",
    "customer": { ...user... },
    "business": { ...business... },
    "items": [...],
    "total": 299,
    "status": "delivered",
    "paymentStatus": "paid",
    "statusHistory": [
      { status: "pending", timestamp: "2024-05-18T10:00:00Z" },
      { status: "confirmed", timestamp: "2024-05-18T10:05:00Z" },
      { status: "delivered", timestamp: "2024-05-18T14:00:00Z" }
    ]
  }
}
```

### Update Order Status
```http
PATCH /orders/{orderId}/status
Authorization: Bearer {token} (business owner)

{
  "status": "confirmed|processing|ready|delivered|cancelled"
}

Response 200:
{
  "success": true,
  "data": { ...updated order... }
}
```

---

## Reviews

### Get Reviews for Business
```http
GET /reviews/business/{businessId}

Response 200:
{
  "success": true,
  "data": [
    {
      "_id": "review_id",
      "reviewer": { "_id", "name" },
      "rating": 5,
      "title": "Excellent service",
      "comment": "...",
      "isVerifiedPurchase": true,
      "createdAt": "2024-05-18T10:00:00Z"
    }
  ]
}
```

### Create Review
```http
POST /reviews
Authorization: Bearer {token}

{
  "businessId": "business_id",
  "listing": "listing_id", // optional
  "order": "order_id", // optional
  "rating": 5,
  "title": "Excellent service",
  "comment": "This is a great review comment"
}

Response 201:
{
  "success": true,
  "data": { ...review... }
}

Errors:
400: Validation failed
401: Unauthorized
409: Already reviewed this business
```

### Delete Review
```http
DELETE /reviews/{reviewId}
Authorization: Bearer {token} (reviewer)

Response 200:
{
  "success": true,
  "message": "Review deleted"
}
```

---

## Search

### Global Search
```http
GET /search?q=mathematics&type=all&limit=10

Query Parameters:
- q: string (min 2 chars) — required
- type: enum (all|businesses|listings) — default: all
- limit: number (default: 10, max: 20)

Response 200:
{
  "success": true,
  "data": {
    "businesses": [
      {
        "_id": "business_id",
        "name": "Business Name",
        "type": "education",
        "averageRating": 4.7
      }
    ],
    "listings": [
      {
        "_id": "listing_id",
        "title": "Listing Title",
        "price": 299,
        "business": { "name": "Business Name" }
      }
    ]
  },
  "query": "mathematics"
}
```

---

## Admin

### Dashboard Statistics
```http
GET /admin/stats
Authorization: Bearer {token} (admin)

Response 200:
{
  "success": true,
  "data": {
    "stats": {
      "totalUsers": 1234,
      "totalBusinesses": 456,
      "completedOrders": 5678,
      "totalRevenue": 123456
    },
    "monthlyData": [
      { _id: { month: 1 }, orders: 100, revenue: 50000 }
    ],
    "recentOrders": [...],
    "recentUsers": [...],
    "recentBusinesses": [...]
  }
}
```

### Get All Users
```http
GET /admin/users?role=teacher&page=1&limit=20
Authorization: Bearer {token} (admin)

Query Parameters:
- search: string
- role: enum
- page: number
- limit: number

Response 200:
{
  "success": true,
  "data": [ ...users... ],
  "pagination": { ...}
}
```

### Toggle User Block
```http
PATCH /admin/users/{userId}/block
Authorization: Bearer {token} (admin)

Response 200:
{
  "success": true,
  "data": { "_id": "...", "isBlocked": true }
}
```

### Get All Businesses
```http
GET /admin/businesses?status=pending&page=1
Authorization: Bearer {token} (admin)

Query Parameters:
- status: enum (pending|active|suspended|rejected)
- type: enum (education|restaurant|shop)
- page: number
- limit: number

Response 200:
{
  "success": true,
  "data": [ ...businesses... ],
  "pagination": { ...}
}
```

### Update Business Status
```http
PATCH /admin/businesses/{businessId}/status
Authorization: Bearer {token} (admin)

{
  "status": "active|suspended|rejected"
}

Response 200:
{
  "success": true,
  "data": { ...business... }
}
```

---

## Error Handling

All errors follow this format:

```json
{
  "success": false,
  "error": {
    "message": "Error description",
    "statusCode": 400,
    "details": "Additional error details if applicable"
  }
}
```

### Common Status Codes
- `200` — OK
- `201` — Created
- `400` — Bad Request (validation)
- `401` — Unauthorized (auth required)
- `403` — Forbidden (not allowed)
- `404` — Not Found
- `409` — Conflict (duplicate)
- `429` — Too Many Requests (rate limited)
- `500` — Server Error

---

## Rate Limiting

- Global: 100 requests per 15 minutes per IP
- Login: 10 attempts per 15 minutes per IP
- Response headers:
  ```
  X-RateLimit-Limit: 100
  X-RateLimit-Remaining: 95
  X-RateLimit-Reset: 1621382400
  ```

---

## Authentication Headers

All protected endpoints require:
```
Authorization: Bearer {jwt_token}
```

---

## Example Requests

### Register & Login
```bash
# Register
curl -X POST http://localhost:5000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Ahmed",
    "email": "ahmed@example.com",
    "password": "Password123",
    "role": "customer"
  }'

# Login
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "ahmed@example.com",
    "password": "Password123"
  }'
```

### Create Order
```bash
curl -X POST http://localhost:5000/api/orders \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "businessId": "123abc",
    "items": [
      {
        "listing": "456def",
        "title": "Math Course",
        "price": 299,
        "quantity": 1
      }
    ],
    "subtotal": 299,
    "total": 299,
    "orderType": "online"
  }'
```

---

## Changelog

### v1.0.0 — Initial Release
- Core authentication
- Business management
- Listing management
- Order placement
- Reviews system
- Admin dashboard
- Search functionality

