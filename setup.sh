#!/bin/bash
# Digital Lab Inventory System - Setup Script for Bash/Linux/Mac
# Run this script from the project root directory

echo "======================================"
echo "Digital Lab Inventory System Setup"
echo "======================================"
echo ""

# Check if Node.js is installed
echo "Checking prerequisites..."
if ! command -v node &> /dev/null; then
    echo "✗ Node.js is not installed. Please install Node.js 18+ first."
    exit 1
fi

if ! command -v npm &> /dev/null; then
    echo "✗ npm is not installed."
    exit 1
fi

echo "✓ Node.js installed: $(node --version)"
echo "✓ npm installed: $(npm --version)"
echo ""

# Backend Setup
echo "Setting up backend..."
cd backend || exit 1

if [ ! -f .env ]; then
    echo "Creating .env file from .env.example..."
    if [ -f .env.example ]; then
        cp .env.example .env
        echo "✓ .env file created. Please update it with your configuration."
    else
        echo "⚠ .env.example not found. Creating default .env file..."
        cat > .env << EOF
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
EOF
    fi
else
    echo "✓ .env file already exists"
fi

echo "Installing backend dependencies..."
npm install
if [ $? -eq 0 ]; then
    echo "✓ Backend dependencies installed successfully"
else
    echo "✗ Failed to install backend dependencies"
    cd ..
    exit 1
fi

cd ..

echo ""

# Frontend Setup
echo "Setting up frontend..."
cd frontend || exit 1

if [ ! -f .env ]; then
    echo "Creating .env file from .env.example..."
    if [ -f .env.example ]; then
        cp .env.example .env
        echo "✓ .env file created. Please update it with your configuration."
    else
        echo "⚠ .env.example not found. Creating default .env file..."
        cat > .env << EOF
REACT_APP_API_URL=http://localhost:5000/api
REACT_APP_ENABLE_PWA=true
EOF
    fi
else
    echo "✓ .env file already exists"
fi

echo "Installing frontend dependencies..."
npm install
if [ $? -eq 0 ]; then
    echo "✓ Frontend dependencies installed successfully"
else
    echo "✗ Failed to install frontend dependencies"
    cd ..
    exit 1
fi

cd ..

echo ""
echo "======================================"
echo "Setup Complete!"
echo "======================================"
echo ""
echo "Next steps:"
echo "1. Update .env files in backend/ and frontend/ with your configuration"
echo "2. Create PostgreSQL database: createdb lab_inventory_db"
echo "3. Run migrations: cd backend && npm run migrate"
echo "4. Seed data (optional): cd backend && npm run seed"
echo "5. Start backend: cd backend && npm run dev"
echo "6. Start frontend: cd frontend && npm start"
echo ""

