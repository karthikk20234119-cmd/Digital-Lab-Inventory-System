# Quick Fix for Migration Error

## Common Issues and Solutions

### Issue 1: Database Doesn't Exist

**Error**: `database "lab_inventory_db" does not exist`

**Solution**:
```powershell
# Create the database using PostgreSQL
psql -U postgres -c "CREATE DATABASE lab_inventory_db;"
```

Or using pgAdmin:
1. Open pgAdmin
2. Connect to your PostgreSQL server
3. Right-click on "Databases" → "Create" → "Database"
4. Name: `lab_inventory_db`
5. Click "Save"

### Issue 2: Connection Failed

**Error**: `Connection refused` or `password authentication failed`

**Solution**:
1. Check PostgreSQL is running:
   ```powershell
   # Windows
   Get-Service -Name postgresql*
   ```

2. Update `.env` file in `backend/`:
   ```env
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=lab_inventory_db
   DB_USER=postgres
   DB_PASSWORD=your_actual_password
   ```

### Issue 3: Foreign Key Constraint Error

**Error**: `relation "users" does not exist` (or similar)

**Solution**: Fixed in migration file - the foreign key is now added after all tables are created.

### Issue 4: ENUM Type Already Exists

**Error**: `type "enum_users_role" already exists`

**Solution**: 
```powershell
# Drop and recreate the database
cd backend
npm run migrate:undo:all
npm run migrate
```

Or manually:
```sql
DROP DATABASE lab_inventory_db;
CREATE DATABASE lab_inventory_db;
```

### Issue 5: Sequelize CLI Not Found

**Error**: `sequelize-cli: command not found`

**Solution**:
```powershell
npm install -g sequelize-cli
```

Or use local version:
```powershell
npx sequelize-cli db:migrate
```

## Step-by-Step Migration

1. **Ensure PostgreSQL is running**
   ```powershell
   # Check PostgreSQL service
   Get-Service postgresql*
   ```

2. **Create database** (if not exists)
   ```powershell
   psql -U postgres -c "CREATE DATABASE lab_inventory_db;"
   ```

3. **Check .env file** in `backend/` directory:
   ```env
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=lab_inventory_db
   DB_USER=postgres
   DB_PASSWORD=your_password
   ```

4. **Run migration**:
   ```powershell
   cd backend
   npm run migrate
   ```

5. **If migration fails, check logs**:
   ```powershell
   npm run migrate 2>&1 | Tee-Object -FilePath migrate.log
   ```

6. **Reset and retry** (if needed):
   ```powershell
   # Drop all tables
   npm run migrate:undo:all
   
   # Run migrations again
   npm run migrate
   ```

## Manual Database Creation (SQL)

If migrations fail, you can create the database manually:

```sql
-- Connect to PostgreSQL
psql -U postgres

-- Create database
CREATE DATABASE lab_inventory_db;

-- Connect to the new database
\c lab_inventory_db

-- Run migrations using Sequelize
-- (From backend directory: npm run migrate)
```

## Verify Migration

After successful migration, verify tables were created:

```powershell
psql -U postgres -d lab_inventory_db -c "\dt"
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

2. **Verify data**:
   ```powershell
   psql -U postgres -d lab_inventory_db -c "SELECT * FROM departments;"
   psql -U postgres -d lab_inventory_db -c "SELECT email, role FROM users;"
   ```

3. **Start backend server**:
   ```powershell
   npm run dev
   ```

