# Git Installation Helper Script
# Run this script to install Git on Windows

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Git Installation Helper" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if Git is already installed
try {
    $gitVersion = git --version 2>$null
    Write-Host "✅ Git is already installed: $gitVersion" -ForegroundColor Green
    Write-Host ""
    Write-Host "You can now use git commands!" -ForegroundColor Green
    exit 0
} catch {
    Write-Host "Git is not installed." -ForegroundColor Yellow
}

Write-Host "Checking available installation methods..." -ForegroundColor Yellow
Write-Host ""

# Method 1: Try Winget (Windows Package Manager)
Write-Host "Method 1: Trying Winget (Windows Package Manager)..." -ForegroundColor Cyan
try {
    $winget = Get-Command winget -ErrorAction Stop
    Write-Host "✅ Winget found! Installing Git..." -ForegroundColor Green
    
    winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements
    
    Write-Host ""
    Write-Host "✅ Git installation initiated via Winget!" -ForegroundColor Green
    Write-Host "Please restart PowerShell and run: git --version" -ForegroundColor Yellow
    exit 0
} catch {
    Write-Host "⚠️  Winget not available." -ForegroundColor Yellow
}

Write-Host ""

# Method 2: Try Chocolatey
Write-Host "Method 2: Trying Chocolatey..." -ForegroundColor Cyan
try {
    $choco = Get-Command choco -ErrorAction Stop
    Write-Host "✅ Chocolatey found! Installing Git..." -ForegroundColor Green
    
    choco install git -y
    
    Write-Host ""
    Write-Host "✅ Git installation initiated via Chocolatey!" -ForegroundColor Green
    Write-Host "Please restart PowerShell and run: git --version" -ForegroundColor Yellow
    exit 0
} catch {
    Write-Host "⚠️  Chocolatey not available." -ForegroundColor Yellow
}

Write-Host ""

# Method 3: Manual Installation Instructions
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Manual Installation Required" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "No package manager found. Please install Git manually:" -ForegroundColor Yellow
Write-Host ""
Write-Host "Step 1: Download Git for Windows" -ForegroundColor White
Write-Host "   URL: https://git-scm.com/download/win" -ForegroundColor Cyan
Write-Host ""
Write-Host "Step 2: Run the installer" -ForegroundColor White
Write-Host "   - Use default options" -ForegroundColor Gray
Write-Host "   - IMPORTANT: Choose 'Git from the command line and also from 3rd-party software'" -ForegroundColor Yellow
Write-Host "   - Click 'Install'" -ForegroundColor Gray
Write-Host ""
Write-Host "Step 3: Restart PowerShell" -ForegroundColor White
Write-Host "   - Close this window" -ForegroundColor Gray
Write-Host "   - Open a new PowerShell window" -ForegroundColor Gray
Write-Host ""
Write-Host "Step 4: Verify installation" -ForegroundColor White
Write-Host "   git --version" -ForegroundColor Cyan
Write-Host ""
Write-Host "Step 5: Clone your repository" -ForegroundColor White
Write-Host "   git clone https://github.com/karthikk20234119-cmd/Digital-Lab-Inventory-System.git" -ForegroundColor Cyan
Write-Host ""

# Offer to open download page
$response = Read-Host "Would you like to open the Git download page in your browser? (Y/N)"
if ($response -eq 'Y' -or $response -eq 'y') {
    Start-Process "https://git-scm.com/download/win"
    Write-Host ""
    Write-Host "✅ Opening download page..." -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Alternative: Continue Without Git" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Your project already exists at:" -ForegroundColor White
Write-Host "   D:\digital-lab-inventory-system" -ForegroundColor Cyan
Write-Host ""
Write-Host "You don't need Git to run the application!" -ForegroundColor Yellow
Write-Host "See HOW_TO_RUN.md to continue with setup." -ForegroundColor White
Write-Host ""


