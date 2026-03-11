#!/bin/bash

# Create deployment package for Azure App Service
# This script creates a zip file with all necessary files for deployment

set -e

echo "📦 Creating Azure App Service deployment package..."

# Remove existing package if it exists
if [ -f "app.zip" ]; then
    echo "🗑️ Removing existing app.zip..."
    rm app.zip
fi

# Create the deployment package
echo "📁 Packaging application files..."
zip -r app.zip . \
    -x "*.git*" \
    "*.DS_Store*" \
    "deploy-azure.sh" \
    "package.sh" \
    "*.md" \
    "test_api.py" \
    "start.sh" \
    "Dockerfile" \
    "docker-compose.yml" \
    "app.yaml" \
    "azure-app-service.yaml" \
    "web.config" \
    ".venv/*" \
    "__pycache__/*" \
    "*.pyc" \
    "*.pyo" \
    "*.pyd" \
    ".Python" \
    "env/*" \
    "venv/*" \
    ".env" \
    ".venv"

echo "✅ Deployment package created: app.zip"
echo "📊 Package contents:"
unzip -l app.zip

echo ""
echo "🚀 Ready for deployment!"
echo "   Run: ./deploy-azure.sh"
echo "   Or manually deploy app.zip to Azure App Service"
