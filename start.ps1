# CoreTech-Web Startup Script (Windows PowerShell)
# This script starts the CoreTech-Web project with Docker Compose

Write-Host ""
Write-Host "================================" -ForegroundColor Cyan
Write-Host "  CoreTech-Web Startup Script" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# Check if Docker is installed
try {
    docker --version | Out-Null
    Write-Host "✓ Docker is available" -ForegroundColor Green
} catch {
    Write-Host "❌ Docker is not installed!" -ForegroundColor Red
    Write-Host "Please install Docker Desktop from: https://www.docker.com/products/docker-desktop"
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""

# Option menu
Write-Host "How would you like to start CoreTech-Web?" -ForegroundColor Yellow
Write-Host ""
Write-Host "1) With Docker (recommended) - includes MySQL, API & Frontend"
Write-Host "2) Manual setup - start services separately"
Write-Host ""

$choice = Read-Host "Select option (1 or 2)"

if ($choice -eq "1") {
    Write-Host ""
    Write-Host "Starting CoreTech-Web with Docker Compose..." -ForegroundColor Cyan
    Write-Host ""
    
    docker compose up --build -d
    
    Start-Sleep -Seconds 3
    
    Write-Host ""
    Write-Host "================================" -ForegroundColor Green
    Write-Host "  ✓ CoreTech-Web is running!" -ForegroundColor Green
    Write-Host "================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "📱 Frontend:     http://localhost:5173" -ForegroundColor Yellow
    Write-Host "🔌 API:          http://localhost:4000/api" -ForegroundColor Yellow
    Write-Host "🗄️  MySQL:        localhost:3307 (root/root)" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "📋 View logs:    docker compose logs -f"
    Write-Host "🛑 Stop:         docker compose down"
    Write-Host ""
    Read-Host "Press Enter to exit"
} elseif ($choice -eq "2") {
    Write-Host ""
    Write-Host "Starting services manually..." -ForegroundColor Cyan
    Write-Host ""
    
    # Start backend
    Write-Host "Starting Backend (API on port 4000)..." -ForegroundColor Yellow
    $backendDir = Join-Path $PSScriptRoot "backend"
    Set-Location $backendDir
    npm install 2>$null
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "npm run dev"
    
    Start-Sleep -Seconds 2
    
    # Start frontend
    Write-Host "Starting Frontend (on port 5173)..." -ForegroundColor Yellow
    $frontendDir = Join-Path $PSScriptRoot "frontend"
    Set-Location $frontendDir
    npm install 2>$null
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "npm run dev"
    
    Write-Host ""
    Write-Host "================================" -ForegroundColor Green
    Write-Host "  ✓ Services are starting!" -ForegroundColor Green
    Write-Host "================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "📱 Frontend:     http://localhost:5173" -ForegroundColor Yellow
    Write-Host "🔌 API:          http://localhost:4000/api" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Close the PowerShell windows to stop services."
    Write-Host ""
    Read-Host "Press Enter to exit"
} else {
    Write-Host "❌ Invalid option. Please select 1 or 2." -ForegroundColor Red
    exit 1
}
