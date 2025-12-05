# Run Instructions - Digital Lab Inventory System

## ✅ Dependencies Installed Successfully!

All Flutter dependencies have been resolved and installed.

## Quick Start

### 1. Configure Environment

```bash
# Navigate to mobile directory
cd mobile

# Copy environment template
cp .env.example .env

# Edit .env with your credentials:
# - SUPABASE_URL
# - SUPABASE_ANON_KEY  
# - FIREBASE_PROJECT_ID
# - GOOGLE_AI_API_KEY
```

### 2. Setup Supabase

```bash
# Navigate to supabase directory
cd ../supabase

# Link to your Supabase project
supabase link --project-ref your-project-ref

# Apply database migrations
supabase db reset

# Deploy Edge Functions (deploy all)
supabase functions deploy generate_qr
supabase functions deploy validate_qr
supabase functions deploy approve_borrow
supabase functions deploy issue_item
supabase functions deploy return_item
supabase functions deploy log_damage
supabase functions deploy maintenance_update
supabase functions deploy notify_user
supabase functions deploy ai/forecast_reorder
supabase functions deploy ai/summary_report
supabase functions deploy scheduled_expiry_alert
supabase functions deploy scheduled_low_stock_alert
```

### 3. Run the App

```bash
# Navigate back to mobile directory
cd ../mobile

# Check available devices
flutter devices

# Run on connected device/emulator
flutter run

# Or run in release mode
flutter run --release
```

## Build Commands

### Android APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (for Play Store)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS (macOS only)
```bash
flutter build ios --release
```

## Development Commands

### Hot Reload
- Press `r` in terminal while app is running
- Press `R` for hot restart
- Press `q` to quit

### Debug Mode
```bash
flutter run --debug
```

### Check for Issues
```bash
flutter analyze
flutter doctor
```

## Important Notes

1. **Firebase Setup Required**: 
   - Place `google-services.json` in `android/app/`
   - Place `GoogleService-Info.plist` in `ios/Runner/` (iOS)

2. **Supabase Secrets**:
   - Set `QR_CODE_SECRET` in Supabase dashboard
   - Set `GOOGLE_AI_API_KEY` in Supabase dashboard

3. **First Run**:
   - Create admin user via Supabase dashboard
   - Set up storage buckets
   - Test login functionality

## Troubleshooting

### Build Errors
```bash
flutter clean
flutter pub get
flutter run
```

### Android Issues
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

### iOS Issues (macOS)
```bash
cd ios
pod deintegrate
pod install
cd ..
```

## Project Status

✅ All dependencies installed
✅ Code structure complete
✅ Core features implemented
✅ Ready for development and testing

## Next Steps

1. Configure `.env` file with your credentials
2. Set up Supabase project and deploy migrations
3. Deploy Edge Functions
4. Run the app and test features
5. Create admin user and test workflows

For detailed setup, see `BUILD_AND_RUN.md` or `QUICK_START.md`

