#!/bin/bash

# CoreTech-Web Startup Script (Linux/Mac)
# This script starts the CoreTech-Web project with Docker Compose

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

echo "================================"
echo "  CoreTech-Web Startup Script"
echo "================================"
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed!"
    echo "Please install Docker from: https://docs.docker.com/get-docker/"
    exit 1
fi

# Check if Docker daemon is running
if ! docker info &> /dev/null; then
    echo "❌ Docker daemon is not running!"
    echo "Please start Docker and try again."
    exit 1
fi

echo "✓ Docker is available"
echo ""

# Option menu
echo "How would you like to start CoreTech-Web?"
echo ""
echo "1) With Docker (recommended) - includes MySQL, API & Frontend"
echo "2) Manual setup - start services separately"
echo ""
read -p "Select option (1 or 2): " choice

case $choice in
    1)
        echo ""
        echo "Starting CoreTech-Web with Docker Compose..."
        echo ""
        docker compose up --build -d
        
        # Wait a bit for services to start
        sleep 3
        
        echo ""
        echo "================================"
        echo "  ✓ CoreTech-Web is running!"
        echo "================================"
        echo ""
        echo "📱 Frontend:     http://localhost:5173"
        echo "🔌 API:          http://localhost:4000/api"
        echo "🗄️  MySQL:        localhost:3307 (root/root)"
        echo ""
        echo "📋 View logs:    docker compose logs -f"
        echo "🛑 Stop:         docker compose down"
        echo ""
        ;;
    2)
        echo ""
        echo "Starting services manually..."
        echo ""
        
        # Start backend
        echo "Starting Backend (API on port 4000)..."
        cd "$PROJECT_DIR/backend"
        npm install 2>/dev/null || true
        npm run dev &
        BACKEND_PID=$!
        
        # Start frontend
        echo "Starting Frontend (on port 5173)..."
        cd "$PROJECT_DIR/frontend"
        npm install 2>/dev/null || true
        npm run dev &
        FRONTEND_PID=$!
        
        echo ""
        echo "================================"
        echo "  ✓ Services are starting!"
        echo "================================"
        echo ""
        echo "📱 Frontend:     http://localhost:5173"
        echo "🔌 API:          http://localhost:4000/api"
        echo ""
        echo "Press Ctrl+C to stop all services..."
        echo ""
        
        # Wait for both processes
        wait $BACKEND_PID $FRONTEND_PID
        ;;
    *)
        echo "❌ Invalid option. Please select 1 or 2."
        exit 1
        ;;
esac
