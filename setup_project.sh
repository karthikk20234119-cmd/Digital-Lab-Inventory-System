#!/bin/bash

# Digital Lab Inventory System - Setup Script
# This script sets up the project for development

set -e

echo "🚀 Setting up Digital Lab Inventory System..."

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check Flutter installation
echo -e "${YELLOW}Checking Flutter installation...${NC}"
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}Flutter is not installed. Please install Flutter first.${NC}"
    exit 1
fi

FLUTTER_VERSION=$(flutter --version | head -n 1)
echo -e "${GREEN}Found: $FLUTTER_VERSION${NC}"

# Check Supabase CLI
echo -e "${YELLOW}Checking Supabase CLI...${NC}"
if ! command -v supabase &> /dev/null; then
    echo -e "${YELLOW}Supabase CLI not found. Installing...${NC}"
    # Install Supabase CLI (adjust for your OS)
    echo "Please install Supabase CLI manually: https://supabase.com/docs/guides/cli"
else
    echo -e "${GREEN}Supabase CLI found${NC}"
fi

# Setup Flutter project
echo -e "${YELLOW}Setting up Flutter project...${NC}"
cd mobile

# Get dependencies
echo "Installing Flutter dependencies..."
flutter pub get

# Generate code
echo "Generating code..."
flutter pub run build_runner build --delete-conflicting-outputs || echo "Code generation skipped (no build_runner config)"

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    echo -e "${YELLOW}Creating .env file from template...${NC}"
    cp .env.example .env
    echo -e "${GREEN}.env file created. Please update it with your credentials.${NC}"
else
    echo -e "${GREEN}.env file already exists${NC}"
fi

cd ..

# Setup Supabase
echo -e "${YELLOW}Setting up Supabase...${NC}"
cd supabase

# Check if Supabase is initialized
if [ ! -f "config.toml" ]; then
    echo -e "${YELLOW}Supabase not initialized. Please run 'supabase init' first.${NC}"
else
    echo -e "${GREEN}Supabase configuration found${NC}"
fi

cd ..

echo -e "${GREEN}✅ Setup complete!${NC}"
echo ""
echo "Next steps:"
echo "1. Update mobile/.env with your Supabase and Firebase credentials"
echo "2. Run 'supabase db reset' in the supabase/ directory to apply migrations"
echo "3. Deploy Edge Functions: 'supabase functions deploy <function-name>'"
echo "4. Run 'flutter run' in the mobile/ directory to start the app"
echo ""
echo "For detailed instructions, see BUILD_AND_RUN.md"

