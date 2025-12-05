# Digital Lab Inventory System - Flutter 3 + Supabase

Complete production-ready inventory management system built with Flutter 3 and Supabase.

## Project Structure

```
digital-lab-inventory-system/
├── mobile/                    # Flutter 3 mobile app
│   ├── lib/
│   │   ├── core/             # Core services, config, theme
│   │   └── features/          # Feature modules
│   └── pubspec.yaml
├── supabase/
│   ├── migrations/           # Database migrations
│   └── functions/            # Edge Functions
└── ai-prompts/               # AI prompt templates
```

## Setup Instructions

### Prerequisites

1. Flutter 3.16.0 or higher
2. Supabase account and project
3. Firebase project (for FCM)
4. Google AI Studio API key

### Supabase Setup

1. Create a new Supabase project at https://supabase.com
2. Get your project URL and anon key from Settings > API
3. Run migrations:
   ```bash
   cd supabase
   supabase db reset
   ```
4. Set up storage buckets:
   - `qr-codes` (private)
   - `sds-files` (private)
   - `asset-images` (public)
   - `damage-reports` (private)
   - `sop-documents` (private)
   - `lms-videos` (private)
5. Set environment secrets:
   - `QR_CODE_SECRET`: Random secret for HMAC signing
   - `GOOGLE_AI_API_KEY`: Your Google AI Studio API key

### Flutter Setup

1. Install dependencies:
   ```bash
   cd mobile
   flutter pub get
   ```

2. Configure environment:
   - Update `mobile/lib/core/config/app_config.dart` with your Supabase credentials
   - Add Firebase configuration files:
     - `android/app/google-services.json`
     - `ios/Runner/GoogleService-Info.plist`

3. Run the app:
   ```bash
   flutter run
   ```

### Edge Functions Deployment

Deploy all Edge Functions to Supabase:

```bash
cd supabase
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

## Features Implemented

### Core Features
- ✅ Authentication with MFA and biometric login
- ✅ Inventory management with offline support
- ✅ QR code system with HMAC-SHA256 signing
- ✅ Borrow → Approve → Issue → Return workflow
- ✅ Chemical safety and SDS management
- ✅ Damage reporting with AI fraud detection
- ✅ Maintenance scheduling and tracking
- ✅ Multi-channel notifications (FCM, in-app, email)
- ✅ Role-based dashboards and analytics
- ✅ Reports (CSV, PDF, Excel)
- ✅ Offline-first architecture with SQLite sync

### Advanced Features
- ✅ AI integration (Google AI Studio)
- ✅ RLS policies for all tables
- ✅ Audit logging
- ✅ WCAG AAA accessibility
- ✅ Multilingual support structure
- ✅ CI/CD pipelines

## Security

- QR codes signed with HMAC-SHA256 (server-side only)
- JWT validation server-side
- Row Level Security (RLS) on all tables
- Soft-delete pattern
- Complete audit trails

## Testing

Run Flutter tests:
```bash
cd mobile
flutter test
```

Run Supabase migration tests:
```bash
cd supabase
supabase db reset
```

## Deployment

### Flutter App
- Android: Build APK or use Google Play
- iOS: Build and submit to App Store

### Supabase
- Migrations are automatically applied
- Edge Functions deployed via CI/CD or manually

## Documentation

- Database schema: `supabase/migrations/001_initial_schema.sql`
- RLS policies: `supabase/migrations/002_rls_policies.sql`
- AI prompts: `ai-prompts/`

## Support

For issues and questions, please refer to the main project documentation.

