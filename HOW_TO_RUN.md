# How to Run the Digital Lab Inventory System

Complete step-by-step guide to run the project from scratch.

## Prerequisites

- ✅ Node.js 18+ installed
- ✅ npm 9+ installed
- ✅ PostgreSQL 14+ installed (or Docker)
- ✅ Git (optional)

## Quick Start (5 Steps)

### Step 1: Install Dependencies

**Windows PowerShell:**
```powershell
# Install backend dependencies
cd backend
npm install

# Install frontend dependencies
cd ..\frontend
npm install
```

**Linux/Mac Bash:**
```bash
# Install backend dependencies
cd backend && npm install

# Install frontend dependencies
cd ../frontend && npm install
```

### Step 2: Setup Database

**Option A: Using PostgreSQL (Local)**

1. **Start PostgreSQL Service**:
   ```powershell
   # Windows - Check if running
   Get-Service postgresql*
   
   # If not running, start it:
   Start-Service postgresql-x64-14  # Adjust version number
   ```

2. **Create Database**:
   ```powershell
   psql -U postgres -c "CREATE DATABASE lab_inventory_db;"
   ```

**Option B: Using Docker (Easiest)**

```powershell
# Start PostgreSQL container
docker run --name lab-inventory-db `
  -e POSTGRES_DB=lab_inventory_db `
  -e POSTGRES_USER=postgres `
  -e POSTGRES_PASSWORD=postgres `
  -p 5432:5432 `
  -d postgres:14-alpine
```

**Option C: Using Docker Compose (All Services)**

```powershell
# Start all services (PostgreSQL + Backend + Frontend)
docker-compose up -d
```

### Step 3: Configure Environment Variables

**Backend Configuration:**

1. **Create `.env` file** in `backend/` directory:
   ```powershell
   cd backend
   # Copy from example if exists, or create manually
   ```

2. **Edit `backend/.env`** with your settings:
   ```env
   # Server
   PORT=5000
   NODE_ENV=development

   # Database
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=lab_inventory_db
   DB_USER=postgres
   DB_PASSWORD=postgres  # Change to your PostgreSQL password!

   # JWT (Change these in production!)
   JWT_SECRET=your_jwt_secret_key_minimum_32_characters_long_for_security
   JWT_REFRESH_SECRET=your_refresh_secret_key_minimum_32_characters_long
   JWT_EXPIRE=24h
   JWT_REFRESH_EXPIRE=7d

   # Email (Optional - for development)
   SENDGRID_API_KEY=your_sendgrid_api_key
   EMAIL_FROM=noreply@labinventory.com

   # Frontend URL
   FRONTEND_URL=http://localhost:3000
   ```

**Frontend Configuration:**

1. **Create `.env` file** in `frontend/` directory:
   ```powershell
   cd frontend
   # Copy from example if exists, or create manually
   ```

2. **Edit `frontend/.env`**:
   ```env
   REACT_APP_API_URL=http://localhost:5000/api
   REACT_APP_ENABLE_PWA=true
   ```

### Step 4: Run Database Migrations

```powershell
cd backend

# Test database connection first
node test-db-connection.js

# Run migrations
npm run migrate

# Seed initial data (optional - creates default admin user)
npm run seed
```

**Expected Output:**
```
✅ Database connection successful!
== 001-create-tables: migrating =======
== 001-create-tables: migrated (0.xxx s)
```

### Step 5: Start the Application

**Terminal 1 - Backend Server:**
```powershell
cd backend
npm run dev
```

**Terminal 2 - Frontend Server:**
```powershell
cd frontend
npm start
```

## Access the Application

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:5000
- **Health Check**: http://localhost:5000/health
- **API Docs**: See `backend/README.md`

## Default Login Credentials

After running `npm run seed`:

- **Email**: `admin@labinventory.com`
- **Password**: `Admin@123`
- **Role**: Admin

**⚠️ Important**: Change these credentials in production!

## Complete Command Sequence

**Windows PowerShell - Complete Setup:**
```powershell
# 1. Install dependencies
cd backend
npm install
cd ..\frontend
npm install

# 2. Setup database (if using local PostgreSQL)
# Create database:
psql -U postgres -c "CREATE DATABASE lab_inventory_db;"

# 3. Configure environment
cd ..\backend
# Create/Edit .env file with your database password

# 4. Test database connection
node test-db-connection.js

# 5. Run migrations
npm run migrate

# 6. Seed data
npm run seed

# 7. Start backend (Terminal 1)
npm run dev

# 8. Start frontend (Terminal 2 - NEW WINDOW)
cd ..\frontend
npm start
```

**Linux/Mac Bash - Complete Setup:**
```bash
# 1. Install dependencies
cd backend && npm install
cd ../frontend && npm install

# 2. Setup database
createdb lab_inventory_db

# 3. Configure environment
cd ../backend
# Create/Edit .env file

# 4. Test connection
node test-db-connection.js

# 5. Run migrations
npm run migrate

# 6. Seed data
npm run seed

# 7. Start backend (Terminal 1)
npm run dev

# 8. Start frontend (Terminal 2)
cd ../frontend && npm start
```

## Using Docker Compose (All-in-One)

**Simplest way - Run everything with one command:**

```powershell
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop all services
docker-compose down

# Run migrations inside container
docker-compose exec backend npm run migrate

# Seed data
docker-compose exec backend npm run seed
```

## Verification Steps

### 1. Check Backend is Running

```powershell
# Test health endpoint
curl http://localhost:5000/health

# Or visit in browser:
# http://localhost:5000/health
```

**Expected Response:**
```json
{
  "status": "OK",
  "timestamp": "2024-...",
  "uptime": ...
}
```

### 2. Check Frontend is Running

Visit: http://localhost:3000

You should see the login page.

### 3. Check Database Tables

```powershell
psql -U postgres -d lab_inventory_db -c "\dt"
```

Should show 10 tables:
- departments
- users
- asset_categories
- assets
- transactions
- maintenance_logs
- notifications
- audit_logs
- qr_codes
- consumables_stock

## Troubleshooting

### Backend won't start

1. **Check if port 5000 is available**:
   ```powershell
   netstat -ano | findstr :5000
   ```

2. **Check database connection**:
   ```powershell
   cd backend
   node test-db-connection.js
   ```

3. **Check .env file exists and is configured**:
   ```powershell
   cd backend
   Get-Content .env
   ```

### Frontend won't start

1. **Check if port 3000 is available**:
   ```powershell
   netstat -ano | findstr :3000
   ```

2. **Check .env file**:
   ```powershell
   cd frontend
   Get-Content .env
   ```

3. **Clear cache and reinstall**:
   ```powershell
   cd frontend
   Remove-Item -Recurse -Force node_modules
   Remove-Item -Force package-lock.json
   npm install
   ```

### Migration errors

See `MIGRATION_TROUBLESHOOTING.md` for detailed solutions.

### Database connection errors

1. **Check PostgreSQL is running**:
   ```powershell
   Get-Service postgresql*
   ```

2. **Verify credentials in .env**:
   ```powershell
   cd backend
   Get-Content .env | Select-String "DB_"
   ```

3. **Test connection manually**:
   ```powershell
   psql -U postgres -h localhost -p 5432
   ```

## Quick Reference

### Common Commands

```powershell
# Backend
cd backend
npm run dev          # Start development server
npm run migrate      # Run database migrations
npm run migrate:undo # Undo last migration
npm run seed         # Seed initial data
npm test             # Run tests

# Frontend
cd frontend
npm start            # Start development server
npm run build        # Build for production
npm test             # Run tests

# Database
psql -U postgres -d lab_inventory_db  # Connect to database
\dt                                   # List tables (inside psql)
\q                                    # Quit psql
```

### Development Workflow

1. **Start database** (if using local PostgreSQL)
2. **Start backend**: `cd backend && npm run dev`
3. **Start frontend**: `cd frontend && npm start`
4. **Access app**: http://localhost:3000
5. **Login**: Use default credentials above

### Production Deployment

See `docs/DEPLOYMENT.md` for production deployment instructions.

## Next Steps

After successfully running the application:

1. ✅ Login with default credentials
2. ✅ Explore the dashboard
3. ✅ Add departments
4. ✅ Add assets
5. ✅ Test QR code scanning
6. ✅ Test issue/return workflow
7. ✅ View reports

## Getting Help

- **Database Issues**: See `DATABASE_SETUP.md`
- **Migration Issues**: See `MIGRATION_TROUBLESHOOTING.md`
- **Deployment**: See `docs/DEPLOYMENT.md`
- **PowerShell Commands**: See `POWERSHELL_COMMANDS.md`

## Summary

**Minimum Steps to Run:**

1. `cd backend && npm install`
2. `cd ../frontend && npm install`
3. Create database: `psql -U postgres -c "CREATE DATABASE lab_inventory_db;"`
4. Configure `.env` files (backend and frontend)
5. `cd backend && npm run migrate && npm run seed`
6. `cd backend && npm run dev` (Terminal 1)
7. `cd frontend && npm start` (Terminal 2)
8. Open http://localhost:3000

That's it! 🎉

