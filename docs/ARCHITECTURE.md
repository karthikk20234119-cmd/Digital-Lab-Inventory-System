# System Architecture Documentation

## Overview

The Digital Lab Inventory System follows a three-tier architecture with clear separation of concerns:

```
┌─────────────────────────────────────────────────────┐
│                    Client Layer                     │
│  ┌──────────────┐  ┌──────────────┐               │
│  │   Browser    │  │  Mobile PWA  │               │
│  │  (React.js)  │  │  (React.js)  │               │
│  └──────┬───────┘  └──────┬───────┘               │
└─────────┼──────────────────┼───────────────────────┘
          │                  │
          │ HTTPS/HTTP       │
          │                  │
┌─────────▼──────────────────▼───────────────────────┐
│                 Application Layer                  │
│  ┌──────────────┐  ┌──────────────┐               │
│  │  Frontend    │  │   Backend    │               │
│  │  (Port 3000) │  │ (Port 5000)  │               │
│  └──────┬───────┘  └──────┬───────┘               │
│         │                  │                       │
│         │                  │                       │
│         │  ┌──────────────┐│                       │
│         │  │  Nginx       ││                       │
│         │  │  (Reverse    ││                       │
│         │  │   Proxy)     ││                       │
│         │  └──────────────┘│                       │
└─────────┼──────────────────┼───────────────────────┘
          │                  │
          │                  │ SQL
          │                  │
┌─────────▼──────────────────▼───────────────────────┐
│                   Data Layer                       │
│  ┌─────────────────────────────────────────────┐  │
│  │          PostgreSQL Database                │  │
│  │  - Users, Assets, Transactions              │  │
│  │  - Notifications, Audit Logs                │  │
│  └─────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────┘
```

## Component Architecture

### Frontend Architecture

```
┌─────────────────────────────────────┐
│          React Application          │
├─────────────────────────────────────┤
│  ┌──────────┐  ┌──────────┐        │
│  │  Pages   │  │Components│        │
│  └────┬─────┘  └────┬─────┘        │
│       │             │               │
│  ┌────▼─────────────▼─────┐        │
│  │    Context API          │        │
│  │  (Auth, State)          │        │
│  └────┬─────────────────┬──┘        │
│       │                 │            │
│  ┌────▼─────┐    ┌──────▼─────┐    │
│  │   API    │    │   Router   │    │
│  │  Client  │    │            │    │
│  └────┬─────┘    └────────────┘    │
│       │                             │
│       │ Axios                       │
│       │                             │
└───────▼─────────────────────────────┘
        │
        │ HTTP/REST
        │
┌───────▼─────────────────────────────┐
│         Backend API                 │
└─────────────────────────────────────┘
```

### Backend Architecture

```
┌─────────────────────────────────────┐
│       Express.js Server             │
├─────────────────────────────────────┤
│  ┌──────────┐  ┌──────────┐        │
│  │ Routes   │  │Middleware│        │
│  └────┬─────┘  └────┬─────┘        │
│       │             │               │
│  ┌────▼─────────────▼─────┐        │
│  │    Controllers          │        │
│  │  (Business Logic)       │        │
│  └────┬─────────────────┬──┘        │
│       │                 │            │
│  ┌────▼─────┐    ┌──────▼─────┐    │
│  │ Models   │    │   Utils    │    │
│  │(Sequelize)│   │  (JWT, QR) │    │
│  └────┬─────┘    └────────────┘    │
│       │                             │
│       │ ORM                         │
│       │                             │
└───────▼─────────────────────────────┘
        │
        │ SQL
        │
┌───────▼─────────────────────────────┐
│    PostgreSQL Database              │
└─────────────────────────────────────┘
```

## Authentication Flow

```
User → Frontend → Backend → Database
 │        │         │          │
 │        │         │          │
 │   [1] Login Request         │
 │        │────────>│          │
 │        │         │ [2] Verify Credentials
 │        │         │─────────>│
 │        │         │<─────────│
 │        │         │ [3] Check 2FA
 │        │         │          │
 │   [4] 2FA Code (if enabled) │
 │<───────│         │          │
 │        │         │          │
 │   [5] Verify 2FA            │
 │        │────────>│          │
 │        │         │ [6] Generate JWT
 │        │         │          │
 │ [7] Token        │          │
 │<───────│         │          │
 │        │         │          │
 │ [8] Store Token             │
 │        │         │          │
 │ [9] Use Token for Requests  │
 │        │────────>│          │
 │        │         │ [10] Validate Token
 │        │         │─────────>│
 │        │         │<─────────│
 │        │ [11] Response      │
 │<───────│         │          │
```

## Data Flow: Asset Issue

```
1. User scans QR code
   ↓
2. Frontend decodes QR data
   ↓
3. Frontend calls /api/assets/scan
   ↓
4. Backend validates QR data
   ↓
5. Backend queries database for asset
   ↓
6. Backend returns asset details
   ↓
7. User selects borrower
   ↓
8. Frontend calls /api/transactions/issue
   ↓
9. Backend validates request
   ↓
10. Backend creates transaction record
    ↓
11. Backend updates asset status to "Issued"
    ↓
12. Backend creates notification
    ↓
13. Backend sends email notification
    ↓
14. Backend logs audit trail
    ↓
15. Backend returns success response
    ↓
16. Frontend displays success message
```

## Deployment Architecture

```
┌──────────────────────────────────────┐
│          Cloud Platform              │
│         (AWS/GCP)                    │
├──────────────────────────────────────┤
│                                      │
│  ┌────────────┐   ┌────────────┐    │
│  │   EC2      │   │    S3      │    │
│  │  Instance  │   │  Storage   │    │
│  │            │   │            │    │
│  │ ┌────────┐ │   └────────────┘    │
│  │ │ Docker │ │                     │
│  │ │  App   │ │   ┌────────────┐    │
│  │ └────────┘ │   │   RDS      │    │
│  └────────────┘   │ PostgreSQL │    │
│                   └────────────┘    │
│                                      │
│  ┌─────────────────────────────┐    │
│  │     Load Balancer            │    │
│  │     (Nginx/ALB)              │    │
│  └─────────────────────────────┘    │
│                                      │
└──────────────────────────────────────┘
              │
              │ HTTPS
              │
    ┌─────────▼─────────┐
    │   Domain Name     │
    │  (yourdomain.com) │
    └───────────────────┘
```

## Security Architecture

- **Authentication**: JWT tokens with refresh mechanism
- **Authorization**: Role-based access control (RBAC)
- **2FA**: Time-based one-time passwords (TOTP)
- **Password Hashing**: bcrypt with salt rounds
- **HTTPS**: SSL/TLS encryption for all communications
- **Rate Limiting**: Protection against brute force attacks
- **CORS**: Configured for specific origins
- **Input Validation**: Server-side validation on all inputs
- **SQL Injection Prevention**: ORM with parameterized queries
- **XSS Protection**: Input sanitization and output encoding
- **Audit Trail**: Complete logging of all system actions

## Microservices (Future Enhancement)

```
┌─────────────────────────────────────┐
│      API Gateway                    │
└──────────┬──────────────────────────┘
           │
    ┌──────┼──────┬──────────┐
    │      │      │          │
┌───▼───┐ ┌▼───┐ ┌▼──────┐ ┌▼─────┐
│ Asset │ │Auth│ │Notify │ │Report│
│Service│ │Svc │ │Service│ │Service│
└───────┘ └────┘ └───────┘ └──────┘
```

