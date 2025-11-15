# PowerShell Commands Reference

PowerShell uses `;` instead of `&&` for command chaining. Here are the correct PowerShell commands for this project:

## Quick Setup

Run the automated setup script:
```powershell
.\setup.ps1
```

## Manual Installation

### Backend Setup
```powershell
# Change directory and install (separate commands)
cd backend
npm install

# Or using semicolon (single line)
cd backend; npm install
```

### Frontend Setup
```powershell
# Change directory and install (separate commands)
cd frontend
npm install

# Or using semicolon (single line)
cd frontend; npm install
```

### Running Servers

**Backend (Terminal 1):**
```powershell
cd backend
npm run dev
```

**Frontend (Terminal 2):**
```powershell
cd frontend
npm start
```

## Database Setup

### Run Migrations
```powershell
cd backend
npm run migrate
```

### Seed Initial Data
```powershell
cd backend
npm run seed
```

## Common PowerShell Commands

### Directory Navigation
```powershell
# Change to project root
cd D:\digital-lab-inventory-system

# Change to backend
cd backend

# Change to frontend
cd frontend

# Go back one directory
cd ..

# Go to project root from any subdirectory
cd $PSScriptRoot
```

### Command Chaining
```powershell
# PowerShell uses semicolon (;) instead of &&
cd backend; npm install

# Or use separate lines
cd backend
npm install
```

### Check Versions
```powershell
node --version
npm --version
```

### Run Multiple Commands
```powershell
# Using semicolon
cd backend; npm install; npm run migrate

# Using newline (in script or multi-line)
cd backend
npm install
npm run migrate
```

## PowerShell vs Bash Differences

| Bash | PowerShell | Description |
|------|-----------|-------------|
| `&&` | `;` | Command chaining |
| `\` | `` ` `` | Line continuation |
| `export VAR=value` | `$env:VAR="value"` | Environment variables |
| `echo $VAR` | `echo $env:VAR` | Print environment variable |
| `pwd` | `Get-Location` or `pwd` | Current directory |
| `ls` | `Get-ChildItem` or `ls` | List files |
| `cat` | `Get-Content` or `cat` | View file content |

## Environment Variables in PowerShell

### Set Environment Variable (Session)
```powershell
$env:REACT_APP_API_URL="http://localhost:5000/api"
```

### Set Environment Variable (Persistent)
```powershell
[Environment]::SetEnvironmentVariable("REACT_APP_API_URL", "http://localhost:5000/api", "User")
```

## Troubleshooting

### If scripts are blocked:
```powershell
# Allow script execution (run as Administrator)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### If npm install fails:
```powershell
# Clear npm cache
npm cache clean --force

# Delete node_modules and reinstall
Remove-Item -Recurse -Force node_modules
Remove-Item -Force package-lock.json
npm install
```

### Check if port is in use:
```powershell
# Check port 5000 (backend)
netstat -ano | findstr :5000

# Check port 3000 (frontend)
netstat -ano | findstr :3000
```

## Docker Commands (PowerShell)

```powershell
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# View logs
docker-compose logs -f backend
docker-compose logs -f frontend

# Execute commands in container
docker-compose exec backend npm run migrate
docker-compose exec backend npm run seed
```

