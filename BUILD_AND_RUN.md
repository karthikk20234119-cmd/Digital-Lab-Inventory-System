# Build and Run Instructions

## Quick Start

### 1. Prerequisites Check

```bash
# Check Flutter installation
flutter doctor

# Verify Flutter version (should be 3.16.0+)
flutter --version
```

### 2. Install Dependencies

```bash
# Navigate to mobile directory
cd mobile

# Get Flutter packages
flutter pub get

# Generate code (if using code generation)
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Configure Environment

```bash
# Copy environment template
cp .env.example .env

# Edit .env with your credentials
# - SUPABASE_URL
# - SUPABASE_ANON_KEY
# - FIREBASE_PROJECT_ID
# - GOOGLE_AI_API_KEY
```

### 4. Setup Supabase

```bash
# Navigate to supabase directory
cd ../supabase

# Initialize Supabase (if not already done)
supabase init

# Link to your project (replace with your project ref)
supabase link --project-ref your-project-ref

# Run migrations
supabase db reset

# Deploy Edge Functions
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

### 5. Run the App

#### Android

```bash
cd mobile

# List available devices
flutter devices

# Run on connected device/emulator
flutter run

# Or specify device
flutter run -d <device-id>
```

#### iOS (macOS only)

```bash
cd mobile/ios
pod install
cd ..

# Run on iOS simulator/device
flutter run
```

## Build Commands

### Android

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# App Bundle (for Play Store)
flutter build appbundle --release

# Split APKs by ABI
flutter build apk --split-per-abi --release
```

### iOS (macOS only)

```bash
# Build for iOS
flutter build ios --release

# Build IPA (requires Xcode)
flutter build ipa --release
```

## Development Workflow

### Hot Reload
- Press `r` in terminal to hot reload
- Press `R` to hot restart
- Press `q` to quit

### Debugging
```bash
# Run in debug mode with verbose logging
flutter run --debug --verbose

# Run with specific flavor
flutter run --flavor development
```

### Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/features/inventory/presentation/pages/asset_list_page_test.dart
```

## Troubleshooting

### Common Build Issues

1. **Gradle build failed**
   ```bash
   cd android
   ./gradlew clean
   cd ..
   flutter clean
   flutter pub get
   ```

2. **Pod install failed (iOS)**
   ```bash
   cd ios
   pod deintegrate
   pod install
   cd ..
   ```

3. **Missing dependencies**
   ```bash
   flutter clean
   flutter pub get
   flutter pub upgrade
   ```

4. **Build cache issues**
   ```bash
   flutter clean
   rm -rf build/
   flutter pub get
   ```

### Environment Issues

1. **Supabase connection errors**
   - Verify `.env` file has correct credentials
   - Check Supabase project is active
   - Verify network connectivity

2. **Firebase errors**
   - Ensure `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) is in place
   - Verify Firebase project is configured correctly

3. **Missing API keys**
   - Check all required keys are in `.env`
   - Verify keys are valid and not expired

## Production Build Checklist

- [ ] Update version in `pubspec.yaml`
- [ ] Configure signing for Android/iOS
- [ ] Update app icons and splash screens
- [ ] Test on physical devices
- [ ] Run all tests
- [ ] Check for linting errors: `flutter analyze`
- [ ] Build release version
- [ ] Test release build thoroughly
- [ ] Submit to app stores

## Next Steps After Running

1. **Create Admin User**: Use Supabase dashboard or run seed script
2. **Configure Storage Buckets**: Set up buckets in Supabase Storage
3. **Set Environment Secrets**: Configure QR_CODE_SECRET and GOOGLE_AI_API_KEY in Supabase
4. **Test Features**: 
   - Login/Registration
   - Asset creation
   - QR code generation
   - Borrow workflow

## Support

For issues:
1. Check `flutter doctor` output
2. Review error logs
3. Check Supabase logs
4. Verify all environment variables are set

