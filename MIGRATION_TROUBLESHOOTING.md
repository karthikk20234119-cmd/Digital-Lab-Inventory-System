# Migration Error Troubleshooting Guide

## Current Issue

The migration command is failing with an empty error message. This typically indicates a database connection issue.

## Step-by-Step Solution

### 1. Check PostgreSQL Service Status

**Windows PowerShell:**
```powershell
# Check if PostgreSQL is running
Get-Service postgresql*

# Start PostgreSQL if not running
Start-Service postgresql-x64-14  # Adjust version number as needed

# Or start via Services app:
# Win+R → services.msc → Find PostgreSQL → Right-click → Start
```

**Linux/Mac:**
```bash
# Check status
sudo systemctl status postgresql

# Start if not running
sudo systemctl start postgresql
```

### 2. Verify PostgreSQL Connection

```powershell
# Test PostgreSQL connection
psql -U postgres -h localhost -p 5432

# If it asks for password, enter your PostgreSQL password
# If connection succeeds, you'll see: postgres=#
# Type \q to exit
```

### 3. Create Database (if it doesn't exist)

**Option A: Using psql**
```powershell
# Connect to PostgreSQL
psql -U postgres

# Create database
CREATE DATABASE lab_inventory_db;

# Verify it was created
\l

# Exit
\q
```

**Option B: Using command line**
```powershell
psql -U postgres -c "CREATE DATABASE lab_inventory_db;"
```

**Option C: Using pgAdmin**
1. Open pgAdmin
2. Connect to your PostgreSQL server
3. Right-click on "Databases" → "Create" → "Database"
4. Name: `lab_inventory_db`
5. Click "Save"

### 4. Verify Database Configuration

Check `.env` file in `backend/` directory:

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=lab_inventory_db
DB_USER=postgres
DB_PASSWORD=your_actual_password  # Make sure this is correct!
```

**Common Issues:**
- Wrong password
- Wrong port (default is 5432)
- Database name doesn't exist
- PostgreSQL is not running

### 5. Test Database Connection

```powershell
cd backend
node test-db-connection.js
```

If successful, you'll see:
```
✅ Database connection successful!
✅ Database: lab_inventory_db
✅ Host: localhost
✅ Port: 5432
```

### 6. Run Migration

Once connection is successful:

```powershell
cd backend
npm run migrate
```

### 7. Common Error Messages and Solutions

#### Error: "database does not exist"
**Solution**: Create the database (see step 3)

#### Error: "password authentication failed"
**Solution**: 
1. Check password in `.env` file
2. Reset PostgreSQL password if needed:
   ```powershell
   # Windows - edit pg_hba.conf and restart service
   # Or reset via pgAdmin
   ```

#### Error: "connection refused"
**Solution**:
1. Ensure PostgreSQL is running (step 1)
2. Check if port 5432 is correct
3. Verify firewall settings

#### Error: "relation already exists"
**Solution**:
```powershell
# Drop and recreate database (CAUTION: This deletes all data!)
cd backend
npm run migrate:undo:all
npm run migrate
```

Or manually:
```sql
DROP DATABASE lab_inventory_db;
CREATE DATABASE lab_inventory_db;
```

### 8. Alternative: Use Docker PostgreSQL

If PostgreSQL installation is problematic, use Docker:

```powershell
# Start PostgreSQL in Docker
docker run --name lab-inventory-db `
  -e POSTGRES_DB=lab_inventory_db `
  -e POSTGRES_USER=postgres `
  -e POSTGRES_PASSWORD=postgres `
  -p 5432:5432 `
  -d postgres:14-alpine

# Update .env:
# DB_HOST=localhost
# DB_PORT=5432
# DB_NAME=lab_inventory_db
# DB_USER=postgres
# DB_PASSWORD=postgres
```

### 9. Full Reset (if all else fails)

```powershell
# 1. Drop database
psql -U postgres -c "DROP DATABASE IF EXISTS lab_inventory_db;"

# 2. Create database
psql -U postgres -c "CREATE DATABASE lab_inventory_db;"

# 3. Verify connection
cd backend
node test-db-connection.js

# 4. Run migration
npm run migrate

# 5. Seed data
npm run seed
```

### 10. Check Migration Logs

For more detailed error messages:

```powershell
cd backend
npm run migrate 2>&1 | Tee-Object -FilePath migrate.log
# Check migrate.log file for detailed error
```

## Verification After Migration

Once migration succeeds:

```powershell
# List all tables
psql -U postgres -d lab_inventory_db -c "\dt"

# Check tables
psql -U postgres -d lab_inventory_db -c "SELECT table_name FROM information_schema.tables WHERE table_schema = 'public';"
```

You should see:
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

## Next Steps

After successful migration:

1. **Seed initial data**:
   ```powershell
   cd backend
   npm run seed
   ```

2. **Start backend server**:
   ```powershell
   npm run dev
   ```

3. **Verify in browser**:
   - Backend API: http://localhost:5000/health
   - Should return: `{"status":"OK",...}`

## Still Having Issues?

1. Check PostgreSQL installation:
   ```powershell
   psql --version
   ```

2. Check if port 5432 is in use:
   ```powershell
   netstat -ano | findstr :5432
   ```

3. Check PostgreSQL logs:
   - Windows: `C:\Program Files\PostgreSQL\14\data\log\`
   - Linux: `/var/log/postgresql/`

4. Verify environment variables:
   ```powershell
   cd backend
   node -e "require('dotenv').config(); console.log(process.env.DB_HOST, process.env.DB_NAME)"
   ```

