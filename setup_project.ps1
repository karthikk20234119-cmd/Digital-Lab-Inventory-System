# Digital Lab Inventory System - Setup Script (PowerShell)
# This script sets up the project for development on Windows

Write-Host "🚀 Setting up Digital Lab Inventory System..." -ForegroundColor Cyan

# Check Flutter installation
Write-Host "`nChecking Flutter installation..." -ForegroundColor Yellow
try {
    $flutterVersion = flutter --version 2>&1 | Select-Object -First 1
    Write-Host "Found: $flutterVersion" -ForegroundColor Green
} catch {
    Write-Host "Flutter is not installed. Please install Flutter first." -ForegroundColor Red
    exit 1
}

# Check Supabase CLI
Write-Host "`nChecking Supabase CLI..." -ForegroundColor Yellow
try {
    $supabaseVersion = supabase --version 2>&1
    Write-Host "Supabase CLI found" -ForegroundColor Green
} catch {
    Write-Host "Supabase CLI not found. Please install it manually." -ForegroundColor Yellow
    Write-Host "Visit: https://supabase.com/docs/guides/cli" -ForegroundColor Yellow
}

# Setup Flutter project
Write-Host "`nSetting up Flutter project..." -ForegroundColor Yellow
Set-Location mobile

# Get dependencies
Write-Host "Installing Flutter dependencies..."
flutter pub get

# Generate code
Write-Host "Generating code..."
try {
    flutter pub run build_runner build --delete-conflicting-outputs
} catch {
    Write-Host "Code generation skipped (no build_runner config)" -ForegroundColor Yellow
}

# Create .env file if it doesn't exist
if (-not (Test-Path .env)) {
    Write-Host "`nCreating .env file from template..." -ForegroundColor Yellow
    Copy-Item .env.example .env
    Write-Host ".env file created. Please update it with your credentials." -ForegroundColor Green
} else {
    Write-Host ".env file already exists" -ForegroundColor Green
}

Set-Location ..

# Setup Supabase
Write-Host "`nSetting up Supabase..." -ForegroundColor Yellow
Set-Location supabase

# Check if Supabase is initialized
if (-not (Test-Path config.toml)) {
    Write-Host "Supabase not initialized. Please run 'supabase init' first." -ForegroundColor Yellow
} else {
    Write-Host "Supabase configuration found" -ForegroundColor Green
}

Set-Location ..

Write-Host "`n✅ Setup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:"
Write-Host "1. Update mobile/.env with your Supabase and Firebase credentials"
Write-Host "2. Run 'supabase db reset' in the supabase/ directory to apply migrations"
Write-Host "3. Deploy Edge Functions: 'supabase functions deploy <function-name>'"
Write-Host "4. Run 'flutter run' in the mobile/ directory to start the app"
Write-Host ""
Write-Host "For detailed instructions, see BUILD_AND_RUN.md"

