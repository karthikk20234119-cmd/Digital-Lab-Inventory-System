# Run Mobile App - Quick Guide

## ✅ Supabase Connected!

Your Supabase credentials are already configured in the app.

## Run in Android Emulator

### Step 1: Check Flutter Setup
```bash
cd mobile
flutter doctor
```

### Step 2: List Available Devices
```bash
flutter devices
```

### Step 3: Start Android Emulator

**Option A: Using Android Studio**
1. Open Android Studio
2. Tools > Device Manager
3. Create/Start an Android Virtual Device (AVD)
4. Choose a device (e.g., Pixel 5, API 33)

**Option B: Using Command Line**
```bash
# List available emulators
emulator -list-avds

# Start an emulator (replace with your AVD name)
emulator -avd Pixel_5_API_33
```

### Step 4: Run the App
```bash
# Make sure emulator is running
flutter devices

# Run the app
flutter run

# Or specify the device
flutter run -d <device-id>
```

## Run in iOS Simulator (macOS only)

```bash
# Open iOS Simulator
open -a Simulator

# Run the app
flutter run
```

## First Run Checklist

Before running, ensure:

1. ✅ Supabase database migrations are applied (see RUN_SUPABASE_SETUP.md)
2. ✅ Storage buckets are created
3. ✅ Edge Functions are deployed
4. ✅ Admin user is created
5. ✅ Environment variables are set (already done in .env)

## Expected Behavior

When you run the app:

1. **Login Screen** appears first
2. **Use Admin Credentials**:
   - Email: `admin@labinventory.com`
   - Password: (the one you set in Supabase)
3. **Dashboard** loads after login
4. **Navigation** works with bottom bar

## Troubleshooting

### App Won't Start
```bash
flutter clean
flutter pub get
flutter run
```

### Supabase Connection Error
- Verify credentials in `mobile/.env`
- Check Supabase project is active
- Verify network connection

### Build Errors
- Check Java version (should be 17+)
- Update Gradle if needed
- Run `flutter doctor` for issues

### No Devices Found
- Start an emulator first
- Or connect a physical device via USB
- Enable USB debugging on physical device

## Quick Commands

```bash
# Hot reload (press 'r' while app is running)
r

# Hot restart (press 'R')
R

# Quit (press 'q')
q

# View logs
flutter logs
```

## Test Features

After login, test:
1. ✅ View inventory (should show empty initially)
2. ✅ Add an asset
3. ✅ Generate QR code
4. ✅ Scan QR code
5. ✅ Create borrow request

## Need Help?

- Check `RUN_SUPABASE_SETUP.md` for database setup
- Check `FINAL_SETUP_GUIDE.md` for detailed instructions
- Review error messages in terminal

**Your app is ready to run!** 🚀

