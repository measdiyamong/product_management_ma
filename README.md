# Dart Console POS System

A Point of Sale (POS) system with:
- **Backend**: Node.js + Express + MySQL
- **Frontend**: Dart Console Application

---

## Project Structure

```
pos_project/
├── backend/                   ← Node.js API Server
│   ├── config/
│   │   ├── db.js              ← MySQL connection
│   │   └── setup.sql          ← Database setup script
│   ├── middleware/
│   │   └── auth.js            ← JWT authentication middleware
│   ├── controllers/
│   │   ├── authController.js  ← Login / Logout
│   │   ├── productController.js
│   │   └── orderController.js
│   ├── routes/
│   │   ├── authRoutes.js
│   │   ├── productRoutes.js
│   │   └── orderRoutes.js
│   ├── server.js              ← Main entry point
│   └── package.json
│
└── dart_pos/                  ← Dart Console App
    ├── bin/
    │   └── main.dart          ← Entry point
    ├── lib/
    │   ├── main.dart          ← App logic & menus
    │   ├── models/
    │   │   ├── user.dart
    │   │   ├── product.dart
    │   │   ├── cart.dart
    │   │   └── order.dart
    │   └── services/
    │       ├── api_service.dart
    │       ├── auth_service.dart
    │       ├── product_service.dart
    │       └── order_service.dart
    └── pubspec.yaml
```

---

## Setup Instructions

### Step 1: Setup MySQL Database

1. Open MySQL (e.g., MySQL Workbench or terminal)
2. Run the SQL setup file:

```sql
source /path/to/backend/config/setup.sql
```

Or copy-paste the contents into MySQL directly.

This creates:
- Database: `pos_db`
- Tables: users, categories, products, orders, order_items
- Default users: `admin` / `admin123` and `sale` / `sale123`
- Sample products and categories

---

### Step 2: Start the Backend Server

```bash
cd backend
npm install
node server.js
```

Server runs at: `http://localhost:3000`

**API Endpoints:**
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | /api/auth/login | Login |
| POST | /api/auth/logout | Logout |
| GET | /api/products | Get all products |
| GET | /api/products/:id | Get product by ID |
| GET | /api/products/search?q= | Search products |
| POST | /api/products | Add product (Admin) |
| PUT | /api/products/:id | Update product (Admin) |
| DELETE | /api/products/:id | Delete product (Admin) |
| PATCH | /api/products/:id/stock | Update stock (Admin) |
| POST | /api/orders | Place order |
| GET | /api/orders | Get orders |
| GET | /api/orders/:id | Get order details |

---

### Step 3: Run the Dart Console App

```bash
cd dart_pos
dart pub get
dart run bin/main.dart
```

---

## Default Login Accounts

| Username | Password | Role |
|----------|----------|------|
| admin | admin123 | Admin |
| sale | sale123 | Sale |

---

## Features

### Admin Role
- Login / Logout
- View all products
- View product details
- Search products
- Add / Update / Delete products
- Manage stock quantity
- View all orders & receipts

### Sale Role
- Login / Logout
- View / Search products
- Add products to cart (stored locally)
- View / Update / Remove cart items
- Clear cart
- Place orders (API)
- View order history
- View receipt

---

## Dart Concepts Used

| Concept | Where Used |
|---------|-----------|
| Class & Object | All model classes |
| Parameterized Constructor | User, Product, Cart, Order |
| Factory Constructor | `fromJson()` in all models |
| List & Map | Cart items, JSON parsing |
| Named Parameters | All service methods |
| Future & Async/Await | All API calls |
| JSON Parsing | `fromJson()` factory constructors |
| Exception Handling | try/catch in all features |
| API Calling | ApiService class |
