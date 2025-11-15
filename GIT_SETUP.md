# Git Installation and Setup Guide

## Issue: Git Not Found

The error `git : The term 'git' is not recognized` means Git is not installed or not in your system PATH.

## Solution Options

### Option 1: Install Git for Windows (Recommended)

1. **Download Git**:
   - Visit: https://git-scm.com/download/win
   - Download the installer (it will detect your Windows version)

2. **Install Git**:
   - Run the installer
   - **Important**: During installation, choose "Git from the command line and also from 3rd-party software" when prompted about PATH
   - Keep other default options
   - Click "Install"

3. **Restart PowerShell**:
   - Close all PowerShell windows
   - Open a new PowerShell window

4. **Verify Installation**:
   ```powershell
   git --version
   ```
   Should output: `git version 2.x.x`

5. **Configure Git (First Time)**:
   ```powershell
   git config --global user.name "Your Name"
   git config --global user.email "your.email@example.com"
   ```

6. **Now you can clone**:
   ```powershell
   git clone https://github.com/karthikk20234119-cmd/Digital-Lab-Inventory-System.git
   ```

### Option 2: Use GitHub Desktop (GUI Alternative)

1. **Download GitHub Desktop**:
   - Visit: https://desktop.github.com/
   - Download and install

2. **Clone Repository**:
   - Open GitHub Desktop
   - File → Clone Repository
   - Enter URL: `https://github.com/karthikk20234119-cmd/Digital-Lab-Inventory-System.git`
   - Choose local path
   - Click "Clone"

### Option 3: Download as ZIP (No Git Needed)

If you don't want to install Git:

1. **Download ZIP**:
   - Visit: https://github.com/karthikk20234119-cmd/Digital-Lab-Inventory-System
   - Click "Code" button (green button)
   - Click "Download ZIP"
   - Extract the ZIP file

2. **Navigate to extracted folder**:
   ```powershell
   cd C:\Users\YourUsername\Downloads\Digital-Lab-Inventory-System
   ```

### Option 4: Use Existing Local Project

**Since the project already exists locally**, you can:

1. **Initialize Git in current directory**:
   ```powershell
   cd D:\digital-lab-inventory-system
   git init
   git remote add origin https://github.com/karthikk20234119-cmd/Digital-Lab-Inventory-System.git
   git add .
   git commit -m "Initial commit"
   git branch -M main
   git push -u origin main
   ```

2. **Or pull from remote** (if repo exists):
   ```powershell
   cd D:\digital-lab-inventory-system
   git init
   git remote add origin https://github.com/karthikk20234119-cmd/Digital-Lab-Inventory-System.git
   git pull origin main
   ```

## Quick Installation (Git for Windows)

**Chocolatey (if installed)**:
```powershell
# Install Git using Chocolatey
choco install git -y

# Restart PowerShell after installation
```

**Winget (Windows Package Manager)**:
```powershell
# Install Git using Winget
winget install --id Git.Git -e --source winget

# Restart PowerShell after installation
```

**Manual Download**:
- Visit: https://git-scm.com/download/win
- Download and run installer

## Verify Git Installation

After installing Git:

```powershell
# Check Git version
git --version

# Check Git configuration
git config --global --list

# Test clone
git clone https://github.com/karthikk20234119-cmd/Digital-Lab-Inventory-System.git
```

## Troubleshooting

### Git still not recognized after installation

1. **Restart PowerShell** (or your terminal)
2. **Check PATH**:
   ```powershell
   $env:PATH -split ';' | Select-String git
   ```
3. **Manually add to PATH** (if needed):
   - Git is usually installed at: `C:\Program Files\Git\cmd`
   - Add to System Environment Variables if not there

### Permission denied errors

```powershell
# Use PowerShell as Administrator
# Right-click PowerShell → "Run as Administrator"
```

### SSL Certificate errors

```powershell
# Disable SSL verification (not recommended for production)
git config --global http.sslVerify false
```

## After Git Installation

Once Git is installed, you can:

1. **Clone the repository**:
   ```powershell
   git clone https://github.com/karthikk20234119-cmd/Digital-Lab-Inventory-System.git
   ```

2. **Navigate to project**:
   ```powershell
   cd Digital-Lab-Inventory-System
   ```

3. **Continue with project setup**:
   - See `HOW_TO_RUN.md` for running the application
   - See `DATABASE_SETUP.md` for database setup

## Alternative: Continue Without Git

**If you don't need Git right now**, you can:

1. **Continue working locally** - Your project is already at `D:\digital-lab-inventory-system`
2. **Install Git later** when you need version control
3. **Use GitHub Desktop** for GUI-based Git operations

The project will work fine without Git - it's only needed for version control.

## Summary

**Quick Fix:**
1. Download Git: https://git-scm.com/download/win
2. Install with default options
3. Restart PowerShell
4. Run: `git clone https://github.com/karthikk20234119-cmd/Digital-Lab-Inventory-System.git`

**Or continue with existing local project** - no Git needed to run the application!

