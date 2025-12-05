# 🚀 Quick Start Guide

## Your Supabase Project
- **URL**: https://cgmegogqrnodygkqrunm.supabase.co
- **Project Ref**: cgmegogqrnodygkqrunm
- **API Key**: Already configured in the app ✅

## Step 1: Setup Supabase Database (5 minutes)

### Option A: Quick Setup (Recommended)
1. Go to [Supabase Dashboard](https://supabase.com/dashboard/project/cgmegogqrnodygkqrunm)
2. Click **SQL Editor** in left sidebar
3. Open `SUPABASE_COMPLETE_SETUP.sql` from this project
4. Copy **ALL** contents and paste into SQL Editor
5. Click **Run** (or press Ctrl+Enter)
6. Wait for completion ✅

### Option B: Step-by-Step Setup
1. Run `supabase/migrations/001_initial_schema.sql`
2. Run `supabase/migrations/002_rls_policies.sql`
3. Run `supabase/migrations/003_functions.sql`
4. Run `supabase/migrations/004_seed_data.sql`

### Create Storage Buckets
1. Go to **Storage** in Supabase Dashboard
2. Create these 6 buckets (see `RUN_SUPABASE_SETUP.md` for details):
   - `qr-codes` (private)
   - `sds-files` (private)
   - `asset-images` (public)
   - `damage-reports` (private)
   - `sop-documents` (private)
   - `lms-videos` (private)

### Create Admin User
1. Go to **Authentication** > **Users**
2. Click **"Add user"** > **"Create new user"**
3. Enter:
   - Email: `admin@labinventory.com`
   - Password: (choose a strong password)
   - Auto Confirm User: ✅ Yes
4. After user is created, run this in SQL Editor:

```sql
-- Update user profile to Admin
UPDATE user_profiles 
SET role = 'Admin'::user_role,
    department_id = (SELECT id FROM departments WHERE code = 'FORGE' LIMIT 1),
    first_name = 'Admin',
    last_name = 'User'
WHERE email = 'admin@labinventory.com';
```

## Step 2: Run Mobile App (2 minutes)

### Start Android Emulator
```bash
cd mobile
flutter emulators --launch Medium_Phone_API_36.1
```

Wait for emulator to fully boot (30-60 seconds).

### Run the App
```bash
flutter run
```

The app will:
1. Build and install on emulator
2. Show login screen
3. Use credentials: `admin@labinventory.com` / (your password)

## Step 3: Test the App

After login:
1. ✅ Dashboard loads
2. ✅ Navigate to Inventory
3. ✅ Add a test asset
4. ✅ Generate QR code
5. ✅ Create borrow request

## Troubleshooting

### Database Errors
- Check if tables exist: `SELECT table_name FROM information_schema.tables WHERE table_schema = 'public';`
- If errors, drop and recreate: `DROP TABLE IF EXISTS table_name CASCADE;`

### App Won't Connect
- Verify Supabase URL in `mobile/lib/core/config/app_config.dart`
- Check internet connection
- Verify Supabase project is active

### Build Errors
```bash
flutter clean
flutter pub get
flutter run
```

### Emulator Issues
- Make sure Android SDK is installed
- Check `flutter doctor` for issues
- Try creating a new emulator in Android Studio

## Next Steps

- ✅ Database setup complete
- ✅ App running
- 📱 Start using the system!

For detailed setup, see:
- `RUN_SUPABASE_SETUP.md` - Complete database setup
- `RUN_MOBILE_APP.md` - Mobile app details
- `FINAL_SETUP_GUIDE.md` - Comprehensive guide

## Quick Commands

```bash
# Check Flutter setup
flutter doctor

# List devices
flutter devices

# List emulators
flutter emulators

# Launch emulator
flutter emulators --launch Medium_Phone_API_36.1

# Run app
flutter run

# Hot reload (press 'r' while running)
# Hot restart (press 'R')
# Quit (press 'q')
```

**You're all set! 🎉**
