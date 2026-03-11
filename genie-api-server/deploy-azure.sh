#!/bin/bash

# Azure App Service Deployment Script for Genie API Server
# This script deploys the FastAPI application to Azure App Service
#
# Features:
# - Handles existing resources gracefully (no errors if already exist)
# - Comprehensive error handling and validation
# - Automatic deployment package creation if missing
# - Detailed success/failure reporting
# - Idempotent (can be run multiple times safely)

set -e

# Configuration
RESOURCE_GROUP="adia-lakeflow-test"
APP_SERVICE_PLAN="genie-api-plan"
APP_NAME="genie-api-server"
LOCATION="eastus"
PYTHON_VERSION="3.11"

echo "🚀 Starting Azure App Service deployment for Genie API Server..."

# Check if Azure CLI is installed
if ! command -v az &> /dev/null; then
    echo "❌ Azure CLI is not installed. Please install it first:"
    echo "   https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
    exit 1
fi

# Check if logged in to Azure
if ! az account show &> /dev/null; then
    echo "🔐 Please log in to Azure CLI:"
    az login
    if [ $? -ne 0 ]; then
        echo "❌ Failed to login to Azure CLI"
        exit 1
    fi
fi

# Validate configuration
if [ -z "$RESOURCE_GROUP" ] || [ -z "$APP_SERVICE_PLAN" ] || [ -z "$APP_NAME" ]; then
    echo "❌ Configuration error: Missing required variables"
    echo "   RESOURCE_GROUP: $RESOURCE_GROUP"
    echo "   APP_SERVICE_PLAN: $APP_SERVICE_PLAN"
    echo "   APP_NAME: $APP_NAME"
    exit 1
fi

echo "📋 Current Azure subscription:"
az account show --query "name" -o tsv

# Create resource group (if it doesn't exist)
echo "📦 Checking resource group: $RESOURCE_GROUP"
if az group show --name $RESOURCE_GROUP &> /dev/null; then
    echo "✅ Resource group already exists"
else
    echo "📦 Creating resource group: $RESOURCE_GROUP"
    az group create \
        --name $RESOURCE_GROUP \
        --location $LOCATION \
        --output table
    if [ $? -ne 0 ]; then
        echo "❌ Failed to create resource group"
        exit 1
    fi
fi

# Create App Service plan (if it doesn't exist)
echo "🏗️ Checking App Service plan: $APP_SERVICE_PLAN"
if az appservice plan show --name $APP_SERVICE_PLAN --resource-group $RESOURCE_GROUP &> /dev/null; then
    echo "✅ App Service plan already exists"
else
    echo "🏗️ Creating App Service plan: $APP_SERVICE_PLAN"
    az appservice plan create \
        --name $APP_SERVICE_PLAN \
        --resource-group $RESOURCE_GROUP \
        --location $LOCATION \
        --sku B1 \
        --is-linux \
        --output table
    if [ $? -ne 0 ]; then
        echo "❌ Failed to create App Service plan"
        exit 1
    fi
fi

# Create web app (if it doesn't exist)
echo "🌐 Checking web app: $APP_NAME"
if az webapp show --name $APP_NAME --resource-group $RESOURCE_GROUP &> /dev/null; then
    echo "✅ Web app already exists"
else
    echo "🌐 Creating web app: $APP_NAME"
    az webapp create \
        --name $APP_NAME \
        --resource-group $RESOURCE_GROUP \
        --plan $APP_SERVICE_PLAN \
        --runtime "PYTHON|$PYTHON_VERSION" \
        --output table
    if [ $? -ne 0 ]; then
        echo "❌ Failed to create web app"
        exit 1
    fi
fi

# Configure app settings
echo "⚙️ Configuring app settings..."
az webapp config appsettings set \
    --name $APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --settings \
        PYTHONUNBUFFERED=1 \
        PORT=8000 \
        WEBSITES_PORT=8000 \
        PYTHON_VERSION=3.11 \
        SCM_DO_BUILD_DURING_DEPLOYMENT=true \
    --output table
if [ $? -ne 0 ]; then
    echo "❌ Failed to configure app settings"
    exit 1
fi

# Configure startup command
echo "🚀 Setting startup command..."
az webapp config set \
    --name $APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --startup-file "gunicorn -w 1 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 main:app" \
    --output table
if [ $? -ne 0 ]; then
    echo "❌ Failed to set startup command"
    exit 1
fi

# Enable always on
echo "🔄 Enabling always on..."
az webapp config set \
    --name $APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --always-on true \
    --output table
if [ $? -ne 0 ]; then
    echo "❌ Failed to enable always on"
    exit 1
fi

# Check if deployment package exists
if [ ! -f "app.zip" ]; then
    echo "❌ Deployment package 'app.zip' not found!"
    echo "📦 Creating deployment package..."
    ./package.sh
    if [ $? -ne 0 ]; then
        echo "❌ Failed to create deployment package"
        exit 1
    fi
fi

# Deploy the application
echo "📤 Deploying application..."
az webapp deploy \
    --name $APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --src-path app.zip \
    --type zip \
    --output table
if [ $? -ne 0 ]; then
    echo "❌ Failed to deploy application"
    exit 1
fi

# Get the app URL
echo "🔗 Getting app URL..."
APP_URL=$(az webapp show \
    --name $APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --query "defaultHostName" -o tsv)

if [ $? -ne 0 ] || [ -z "$APP_URL" ]; then
    echo "❌ Failed to get app URL"
    exit 1
fi

echo ""
echo "✅ Deployment completed successfully!"
echo "🌐 Your app is available at: https://$APP_URL"
echo "🏥 Health check endpoint: https://$APP_URL/health"
echo "🤖 Genie API endpoint: https://$APP_URL/api/2.0/genie/spaces/{space_id}/start-conversation"
echo ""
echo "📊 To view logs:"
echo "   az webapp log tail --name $APP_NAME --resource-group $RESOURCE_GROUP"
echo ""
echo "🔧 To update the app:"
echo "   Run this script again after making changes"
echo ""
echo "🧪 Test your deployment:"
echo "   curl https://$APP_URL/health"
