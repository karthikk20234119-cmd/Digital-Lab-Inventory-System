# Database Setup Guide

## Issue Found

1. ✅ `.env` file was missing - **FIXED** (now created)
2. ⚠️ PostgreSQL service not detected - **Needs Setup**

## Solution Options

### Option 1: Install PostgreSQL (Recommended for Development)

#### Windows Installation

1. **Download PostgreSQL**:
   - Visit: https://www.postgresql.org/download/windows/
   - Download PostgreSQL 14 or later installer
   - Run installer and follow prompts
   - **Important**: Remember the password you set for `postgres` user!

2. **After Installation**:
   ```powershell
   # Verify installation
   psql --version

   # Check service status
   Get-Service postgresql*
   ```

3. **Update `.env` file** in `backend/`:
   ```env
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=lab_inventory_db
   DB_USER=postgres
   DB_PASSWORD=your_postgres_password_here
   ```

4. **Create Database**:
   ```powershell
   # Connect to PostgreSQL
   psql -U postgres
   
   # Create database
   CREATE DATABASE lab_inventory_db;
   
   # Exit
   \q
   ```

5. **Run Migration**:
   ```powershell
   cd backend
   npm run migrate
   ```

#### Linux Installation

```bash
# Ubuntu/Debian
sudo apt update
sudo apt install postgresql postgresql-contrib

# Start service
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Create database
sudo -u postgres psql -c "CREATE DATABASE lab_inventory_db;"
```

#### Mac Installation

```bash
# Using Homebrew
brew install postgresql@14
brew services start postgresql@14

# Create database
createdb lab_inventory_db
```

### Option 2: Use Docker (Quick Alternative)

If you have Docker installed, this is the fastest option:

```powershell
# Start PostgreSQL container
docker run --name lab-inventory-db `
  -e POSTGRES_DB=lab_inventory_db `
  -e POSTGRES_USER=postgres `
  -e POSTGRES_PASSWORD=postgres `
  -p 5432:5432 `
  -d postgres:14-alpine

# Update .env file in backend/
DB_HOST=localhost
DB_PORT=5432
DB_NAME=lab_inventory_db
DB_USER=postgres
DB_PASSWORD=postgres

# Test connection
cd backend
node test-db-connection.js

# Run migration
npm run migrate
```

**Note**: Make sure Docker Desktop is running on Windows.

### Option 3: Use Docker Compose (Easiest)

We already have `docker-compose.yml` configured:

```powershell
# Start all services (PostgreSQL + Backend + Frontend)
docker-compose up -d

# Check logs
docker-compose logs -f postgres

# Run migrations inside backend container
docker-compose exec backend npm run migrate

# Seed data
docker-compose exec backend npm run seed
```

## Quick Setup Steps

### Step 1: Choose Your Option

- **Option A**: Install PostgreSQL locally (if you want local development)
- **Option B**: Use Docker (recommended for quick start)

### Step 2: Update `.env` File

Edit `backend/.env` with your PostgreSQL credentials:

```env
# Server
PORT=5000
NODE_ENV=development

# Database - UPDATE THESE VALUES!
DB_HOST=localhost
DB_PORT=5432
DB_NAME=lab_inventory_db
DB_USER=postgres
DB_PASSWORD=postgres  # Change to your actual password!

# JWT - CHANGE THESE IN PRODUCTION!
JWT_SECRET=your_jwt_secret_key_minimum_32_characters_long_for_security
JWT_REFRESH_SECRET=your_refresh_secret_key_minimum_32_characters_long
JWT_EXPIRE=24h
JWT_REFRESH_EXPIRE=7d

# Email (Optional - can leave as is for development)
SENDGRID_API_KEY=your_sendgrid_api_key
EMAIL_FROM=noreply@labinventory.com

# Frontend URL
FRONTEND_URL=http://localhost:3000
```

### Step 3: Create Database

**If using local PostgreSQL:**
```powershell
psql -U postgres -c "CREATE DATABASE lab_inventory_db;"
```

**If using Docker:**
```powershell
docker exec lab-inventory-db psql -U postgres -c "CREATE DATABASE lab_inventory_db;"
```

### Step 4: Test Connection

```powershell
cd backend
node test-db-connection.js
```

Expected output:
```
✅ Database connection successful!
✅ Database: lab_inventory_db
✅ Host: localhost
✅ Port: 5432
```

### Step 5: Run Migration

```powershell
cd backend
npm run migrate
```

Expected output:
```
Sequelize CLI [Node: ..., CLI: ..., ORM: ...]
Loaded configuration file "src\config\database.js".
Using environment "development".

== 001-create-tables: migrating =======
== 001-create-tables: migrated (0.xxx s)
```

### Step 6: Seed Initial Data (Optional)

```powershell
cd backend
npm run seed
```

### Step 7: Start Backend Server

```powershell
cd backend
npm run dev
```

Server should start on `http://localhost:5000`

## Troubleshooting

### Cannot connect to PostgreSQL

1. **Check if PostgreSQL is running**:
   ```powershell
   Get-Service postgresql*
   ```

2. **Start PostgreSQL service** (Windows):
   ```powershell
   Start-Service postgresql-x64-14  # Adjust version
   ```

3. **Verify connection manually**:
   ```powershell
   psql -U postgres -h localhost -p 5432
   ```

### Database already exists

If you get "database already exists" error:

```powershell
# Option 1: Use existing database
# Just run migration: npm run migrate

# Option 2: Drop and recreate (CAUTION: Deletes all data!)
psql -U postgres -c "DROP DATABASE lab_inventory_db;"
psql -U postgres -c "CREATE DATABASE lab_inventory_db;"
npm run migrate
```

### Migration errors

If migration fails:

1. **Check detailed error**:
   ```powershell
   cd backend
   npm run migrate 2>&1 | Tee-Object -FilePath migrate.log
   ```

2. **Reset and retry**:
   ```powershell
   npm run migrate:undo:all
   npm run migrate
   ```

## Verification

After successful setup, verify:

1. **Database exists**:
   ```powershell
   psql -U postgres -c "\l" | findstr lab_inventory_db
   ```

2. **Tables created**:
   ```powershell
   psql -U postgres -d lab_inventory_db -c "\dt"
   ```

3. **Backend server**:
   - Visit: http://localhost:5000/health
   - Should return: `{"status":"OK","timestamp":"...","uptime":...}`

## Next Steps

After database is set up:

1. ✅ Database created
2. ✅ Migration completed
3. ✅ Seed data (optional)
4. ✅ Start backend: `cd backend && npm run dev`
5. ✅ Start frontend: `cd frontend && npm start`
6. ✅ Access app: http://localhost:3000

## Default Credentials (After Seeding)

- **Email**: admin@labinventory.com
- **Password**: Admin@123
- **Role**: Admin

**⚠️ Important**: Change these credentials in production!

