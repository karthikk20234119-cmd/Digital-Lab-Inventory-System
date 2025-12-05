# Flutter Run Script with Java Home Configuration
# This script sets JAVA_HOME and runs Flutter

$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"

Write-Host "JAVA_HOME set to: $env:JAVA_HOME" -ForegroundColor Green
Write-Host "Running Flutter..." -ForegroundColor Green

flutter run

