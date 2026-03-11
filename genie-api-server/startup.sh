#!/bin/bash

# Startup script for Azure App Service
# This ensures dependencies are installed before starting the app

echo "🚀 Starting Genie API Server..."

# Install dependencies if needed
if [ ! -d "venv" ]; then
    echo "📦 Creating virtual environment..."
    python3 -m venv venv
fi

echo "📦 Activating virtual environment..."
source venv/bin/activate

echo "📦 Installing dependencies..."
pip install -r requirements.txt

echo "🌐 Starting FastAPI application with ASGI worker..."
exec gunicorn -w 1 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 --timeout 600 main:app
