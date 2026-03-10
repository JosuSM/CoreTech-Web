@echo off
REM CoreTech-Web Startup Script (Windows Command Prompt)
REM This script starts the CoreTech-Web project with Docker Compose

setlocal enabledelayedexpansion

echo.
echo ================================
echo   CoreTech-Web Startup Script
echo ================================
echo.

REM Check if Docker is installed
docker --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Docker is not installed!
    echo Please install Docker Desktop from: https://www.docker.com/products/docker-desktop
    pause
    exit /b 1
)

echo + Docker is available
echo.

REM Option menu
echo How would you like to start CoreTech-Web?
echo.
echo 1) With Docker (recommended) - includes MySQL, API ^& Frontend
echo 2) Manual setup - start services separately
echo.

set /p choice="Select option (1 or 2): "

if "%choice%"=="1" (
    echo.
    echo Starting CoreTech-Web with Docker Compose...
    echo.
    
    docker compose up --build -d
    
    timeout /t 3 /nobreak
    
    echo.
    echo ================================
    echo   + CoreTech-Web is running!
    echo ================================
    echo.
    echo [Frontend]     http://localhost:5173
    echo [API]          http://localhost:4000/api
    echo [MySQL]        localhost:3307 (root/root)
    echo.
    echo [View logs]    docker compose logs -f
    echo [Stop]         docker compose down
    echo.
    pause
) else if "%choice%"=="2" (
    echo.
    echo Starting services manually...
    echo.
    
    echo Starting Backend (API on port 4000)...
    cd backend
    call npm install >nul 2>&1 || true
    start "Backend - CoreTech-Web" npm run dev
    
    timeout /t 2 /nobreak
    
    echo Starting Frontend (on port 5173)...
    cd ..\frontend
    call npm install >nul 2>&1 || true
    start "Frontend - CoreTech-Web" npm run dev
    
    echo.
    echo ================================
    echo   + Services are starting!
    echo ================================
    echo.
    echo [Frontend]     http://localhost:5173
    echo [API]          http://localhost:4000/api
    echo.
    echo Close the command windows to stop services.
    echo.
    pause
) else (
    echo ERROR: Invalid option. Please select 1 or 2.
    pause
    exit /b 1
)
