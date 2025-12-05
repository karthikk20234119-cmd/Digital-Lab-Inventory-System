# Supabase Database Setup Guide

## Your Supabase Project
- **URL**: https://cgmegogqrnodygkqrunm.supabase.co
- **Project Ref**: cgmegogqrnodygkqrunm

## Step-by-Step Setup

### 1. Run Database Migrations

Go to your Supabase Dashboard: https://supabase.com/dashboard/project/cgmegogqrnodygkqrunm

1. **Navigate to SQL Editor**
   - Click "SQL Editor" in the left sidebar

2. **Run Migrations in Order**:

   **Migration 1: Initial Schema**
   - Open `supabase/migrations/001_initial_schema.sql`
   - Copy ALL contents
   - Paste into SQL Editor
   - Click "Run" or press Ctrl+Enter
   - Wait for completion

   **Migration 2: RLS Policies**
   - Open `supabase/migrations/002_rls_policies.sql`
   - Copy ALL contents
   - Paste into SQL Editor
   - Click "Run"
   - Wait for completion

   **Migration 3: Database Functions**
   - Open `supabase/migrations/003_functions.sql`
   - Copy ALL contents
   - Paste into SQL Editor
   - Click "Run"
   - Wait for completion

   **Migration 4: Seed Data**
   - Open `supabase/migrations/004_seed_data.sql`
   - Copy ALL contents
   - Paste into SQL Editor
   - Click "Run"
   - Wait for completion

### 2. Create Storage Buckets

1. Go to **Storage** in Supabase Dashboard
2. Create these buckets:

   **Bucket 1: qr-codes**
   - Name: `qr-codes`
   - Public: No (Private)
   - File size limit: 10 MB
   - Allowed MIME types: image/png, image/jpeg, image/svg+xml

   **Bucket 2: sds-files**
   - Name: `sds-files`
   - Public: No (Private)
   - File size limit: 50 MB
   - Allowed MIME types: application/pdf

   **Bucket 3: asset-images**
   - Name: `asset-images`
   - Public: Yes
   - File size limit: 10 MB
   - Allowed MIME types: image/png, image/jpeg, image/webp

   **Bucket 4: damage-reports**
   - Name: `damage-reports`
   - Public: No (Private)
   - File size limit: 10 MB
   - Allowed MIME types: image/png, image/jpeg, image/webp

   **Bucket 5: sop-documents**
   - Name: `sop-documents`
   - Public: No (Private)
   - File size limit: 50 MB
   - Allowed MIME types: application/pdf

   **Bucket 6: lms-videos**
   - Name: `lms-videos`
   - Public: No (Private)
   - File size limit: 500 MB
   - Allowed MIME types: video/mp4, video/webm

### 3. Configure Edge Function Secrets

1. Go to **Project Settings** > **Edge Functions** > **Secrets**
2. Add these secrets:

   **QR_CODE_SECRET**
   - Generate a random secret: Use any random string generator
   - Example: `openssl rand -hex 32` (run in terminal)
   - Or use: `your-random-secret-key-here-min-32-chars`

   **GOOGLE_AI_API_KEY**
   - Your Google AI Studio API key
   - Get it from: https://aistudio.google.com/apikey

### 4. Deploy Edge Functions

Using Supabase CLI (recommended):

```bash
cd supabase

# Link to your project
supabase link --project-ref cgmegogqrnodygkqrunm

# Deploy all functions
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

**OR** Deploy via Dashboard:
1. Go to **Edge Functions** in Dashboard
2. Create each function manually by uploading the code

### 5. Create Admin User

After migrations are complete:

1. Go to **Authentication** > **Users** in Supabase Dashboard
2. Click **"Add user"** > **"Create new user"**
3. Enter:
   - Email: `admin@labinventory.com`
   - Password: (set a strong password)
   - Auto Confirm User: Yes
4. After user is created, go to **SQL Editor** and run:

```sql
-- Update user profile to Admin role
UPDATE user_profiles 
SET role = 'Admin'::user_role,
    department_id = (SELECT id FROM departments WHERE code = 'FORGE' LIMIT 1)
WHERE email = 'admin@labinventory.com';
```

### 6. Verify Setup

Run this query in SQL Editor to verify:

```sql
-- Check tables
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;

-- Check departments
SELECT * FROM departments;

-- Check user profiles
SELECT id, email, role, department_id FROM user_profiles;
```

## Quick Setup Script

If you want to run everything at once, you can combine all migration files:

1. Open SQL Editor
2. Copy contents of:
   - `001_initial_schema.sql`
   - `002_rls_policies.sql`
   - `003_functions.sql`
   - `004_seed_data.sql`
3. Paste all together (in order)
4. Run

## Troubleshooting

### Migration Errors
- Check if tables already exist
- Drop existing tables if needed: `DROP TABLE IF EXISTS table_name CASCADE;`
- Run migrations one at a time

### RLS Policy Errors
- Ensure helper functions are created first
- Check user authentication is working

### Storage Bucket Errors
- Verify bucket names match exactly
- Check permissions are set correctly

## Next Steps

After database setup:
1. ✅ Database is ready
2. ✅ Run mobile app: `flutter run`
3. ✅ Login with admin credentials
4. ✅ Start using the system!

