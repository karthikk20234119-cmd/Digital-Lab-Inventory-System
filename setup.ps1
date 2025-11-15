# Digital Lab Inventory System - Setup Script for PowerShell
# Run this script from the project root directory

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Digital Lab Inventory System Setup" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Check if Node.js is installed
Write-Host "Checking prerequisites..." -ForegroundColor Yellow
try {
    $nodeVersion = node --version
    Write-Host "✓ Node.js installed: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Node.js is not installed. Please install Node.js 18+ first." -ForegroundColor Red
    exit 1
}

try {
    $npmVersion = npm --version
    Write-Host "✓ npm installed: $npmVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ npm is not installed." -ForegroundColor Red
    exit 1
}

Write-Host ""

# Backend Setup
Write-Host "Setting up backend..." -ForegroundColor Yellow
Set-Location backend

if (-not (Test-Path ".env")) {
    Write-Host "Creating .env file from .env.example..." -ForegroundColor Yellow
    if (Test-Path ".env.example") {
        Copy-Item ".env.example" ".env"
        Write-Host "✓ .env file created. Please update it with your configuration." -ForegroundColor Green
    } else {
        Write-Host "⚠ .env.example not found. Creating default .env file..." -ForegroundColor Yellow
        @"
# Server
PORT=5000
NODE_ENV=development

# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=lab_inventory_db
DB_USER=postgres
DB_PASSWORD=postgres

# JWT
JWT_SECRET=your_jwt_secret_key_minimum_32_characters_long_for_security
JWT_REFRESH_SECRET=your_refresh_secret_key_minimum_32_characters_long
JWT_EXPIRE=24h
JWT_REFRESH_EXPIRE=7d

# Email Configuration (SendGrid)
SENDGRID_API_KEY=your_sendgrid_api_key
EMAIL_FROM=noreply@labinventory.com

# Frontend URL
FRONTEND_URL=http://localhost:3000
"@ | Out-File -FilePath ".env" -Encoding utf8
    }
} else {
    Write-Host "✓ .env file already exists" -ForegroundColor Green
}

Write-Host "Installing backend dependencies..." -ForegroundColor Yellow
npm install
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Backend dependencies installed successfully" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to install backend dependencies" -ForegroundColor Red
    Set-Location ..
    exit 1
}

Set-Location ..

Write-Host ""

# Frontend Setup
Write-Host "Setting up frontend..." -ForegroundColor Yellow
Set-Location frontend

if (-not (Test-Path ".env")) {
    Write-Host "Creating .env file from .env.example..." -ForegroundColor Yellow
    if (Test-Path ".env.example") {
        Copy-Item ".env.example" ".env"
        Write-Host "✓ .env file created. Please update it with your configuration." -ForegroundColor Green
    } else {
        Write-Host "⚠ .env.example not found. Creating default .env file..." -ForegroundColor Yellow
        @"
REACT_APP_API_URL=http://localhost:5000/api
REACT_APP_ENABLE_PWA=true
"@ | Out-File -FilePath ".env" -Encoding utf8
    }
} else {
    Write-Host "✓ .env file already exists" -ForegroundColor Green
}

Write-Host "Installing frontend dependencies..." -ForegroundColor Yellow
npm install
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Frontend dependencies installed successfully" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to install frontend dependencies" -ForegroundColor Red
    Set-Location ..
    exit 1
}

Set-Location ..

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Update .env files in backend/ and frontend/ with your configuration" -ForegroundColor White
Write-Host "2. Create PostgreSQL database: createdb lab_inventory_db" -ForegroundColor White
Write-Host "3. Run migrations: cd backend; npm run migrate" -ForegroundColor White
Write-Host "4. Seed data (optional): cd backend; npm run seed" -ForegroundColor White
Write-Host "5. Start backend: cd backend; npm run dev" -ForegroundColor White
Write-Host "6. Start frontend: cd frontend; npm start" -ForegroundColor White
Write-Host ""

