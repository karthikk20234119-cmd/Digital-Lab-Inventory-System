# Lab Inventory System - Backend API

RESTful API backend for the Digital Lab Inventory System built with Node.js, Express, and PostgreSQL.

## 🚀 Quick Start

### Prerequisites

- Node.js 18+
- PostgreSQL 14+
- npm 9+

### Installation

```bash
# Install dependencies
npm install

# Copy environment file
cp .env.example .env

# Edit .env with your configuration
```

### Database Setup

```bash
# Create database
createdb lab_inventory_db

# Run migrations
npm run migrate

# Seed initial data (optional)
npm run seed
```

### Run Development Server

```bash
npm run dev
```

Server runs on `http://localhost:5000`

## 📚 API Endpoints

### Authentication

- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - User login
- `GET /api/auth/me` - Get current user
- `POST /api/auth/2fa/enable` - Enable 2FA
- `POST /api/auth/2fa/verify` - Verify 2FA
- `POST /api/auth/2fa/disable` - Disable 2FA
- `POST /api/auth/refresh` - Refresh token
- `POST /api/auth/logout` - Logout

### Assets

- `GET /api/assets` - Get all assets
- `GET /api/assets/:id` - Get asset by ID
- `POST /api/assets` - Create asset (Admin/DeptHead/LabManager)
- `PUT /api/assets/:id` - Update asset (Admin/DeptHead/LabManager/Technician)
- `DELETE /api/assets/:id` - Delete asset (Admin/DeptHead)
- `POST /api/assets/scan` - Scan QR/Barcode
- `POST /api/assets/:id/regenerate-qr` - Regenerate QR code

### Transactions

- `GET /api/transactions` - Get all transactions
- `GET /api/transactions/:id` - Get transaction by ID
- `POST /api/transactions/issue` - Issue asset
- `POST /api/transactions/return` - Return asset

### Departments

- `GET /api/departments` - Get all departments
- `GET /api/departments/:id` - Get department by ID
- `POST /api/departments` - Create department (Admin)
- `PUT /api/departments/:id` - Update department (Admin/DeptHead)
- `DELETE /api/departments/:id` - Delete department (Admin)

### Reports

- `GET /api/reports/spending` - Spending by department
- `GET /api/reports/utilization` - Asset utilization
- `GET /api/reports/borrowing` - Borrowing patterns
- `GET /api/reports/export?reportType=X&format=Y` - Export reports

### Notifications

- `GET /api/notifications` - Get user notifications
- `GET /api/notifications/unread-count` - Get unread count
- `PATCH /api/notifications/:id/read` - Mark as read
- `PATCH /api/notifications/read-all` - Mark all as read
- `DELETE /api/notifications/:id` - Delete notification

### Audit Logs

- `GET /api/audit` - Get audit logs (Admin/Auditor)
- `GET /api/audit/:id` - Get audit log by ID

## 🔐 Authentication

All protected routes require a JWT token in the Authorization header:

```
Authorization: Bearer <token>
```

## 📊 Response Format

### Success Response

```json
{
  "success": true,
  "message": "Operation successful",
  "data": { ... }
}
```

### Error Response

```json
{
  "success": false,
  "message": "Error message",
  "errors": [ ... ]
}
```

## 🧪 Testing

```bash
npm test
```

## 🏗 Project Structure

```
backend/
├── src/
│   ├── config/          # Configuration files
│   ├── controllers/     # Route controllers
│   ├── middleware/      # Express middleware
│   ├── models/          # Sequelize models
│   ├── routes/          # API routes
│   ├── utils/           # Utility functions
│   └── server.js        # Server entry point
├── uploads/             # File uploads
└── package.json
```

## 🔧 Environment Variables

See `.env.example` for all required environment variables.

## 📝 License

MIT

