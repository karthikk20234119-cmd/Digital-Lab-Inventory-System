# Digital Lab Inventory - Flutter Mobile App

## Prerequisites

- Flutter 3.16.0 or higher
- Dart 3.0.0 or higher
- Android Studio / Xcode (for mobile development)
- Supabase account and project
- Firebase project (for FCM)

## Setup Instructions

### 1. Install Dependencies

```bash
cd mobile
flutter pub get
```

### 2. Configure Environment Variables

Copy the example environment file and fill in your credentials:

```bash
cp .env.example .env
```

Edit `.env` with your actual values:
- `SUPABASE_URL`: Your Supabase project URL
- `SUPABASE_ANON_KEY`: Your Supabase anon key
- `FIREBASE_PROJECT_ID`: Your Firebase project ID
- `GOOGLE_AI_API_KEY`: Your Google AI Studio API key

### 3. Android Setup

1. Place your `google-services.json` file in `android/app/`
2. Update `android/app/build.gradle` if needed
3. Ensure minimum SDK is 21 or higher

### 4. iOS Setup (macOS only)

1. Place your `GoogleService-Info.plist` file in `ios/Runner/`
2. Run `pod install` in the `ios/` directory
3. Update bundle identifier if needed

## Running the App

### Development Mode

```bash
# Run on connected device/emulator
flutter run

# Run in debug mode with hot reload
flutter run --debug

# Run in release mode
flutter run --release
```

### Build for Production

#### Android APK
```bash
flutter build apk --release
```

#### Android App Bundle (for Play Store)
```bash
flutter build appbundle --release
```

#### iOS (macOS only)
```bash
flutter build ios --release
```

## Project Structure

```
lib/
├── core/              # Core services and configuration
│   ├── config/        # App configuration
│   ├── services/      # Supabase, SQLite, FCM, etc.
│   ├── theme/         # App theming
│   └── router/        # Navigation
└── features/          # Feature modules
    ├── auth/          # Authentication
    ├── inventory/     # Asset management
    ├── qr/            # QR code scanning
    ├── borrow/        # Borrow workflow
    └── ...
```

## Troubleshooting

### Common Issues

1. **Build errors**: Run `flutter clean` then `flutter pub get`
2. **Missing dependencies**: Check `pubspec.yaml` and run `flutter pub get`
3. **Android build issues**: Ensure Android SDK is properly configured
4. **iOS build issues**: Ensure CocoaPods are installed and run `pod install`

### Getting Help

- Check Flutter documentation: https://flutter.dev/docs
- Check Supabase documentation: https://supabase.com/docs
- Review error messages in the console

