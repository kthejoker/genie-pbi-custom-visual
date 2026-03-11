# Azure App Service FastAPI Deployment Fix

## 🚨 **Issue Identified**

The error `TypeError: FastAPI.__call__() missing 1 required positional argument: 'send'` occurs because:

1. **WSGI vs ASGI**: Gunicorn is trying to use FastAPI as a WSGI application
2. **FastAPI is ASGI**: FastAPI requires an ASGI server, not WSGI
3. **Wrong Worker Type**: Need to use `uvicorn.workers.UvicornWorker` instead of default sync worker

## ✅ **Fixes Applied**

### **Fix 1: Updated Startup Command**
Changed from:
```bash
gunicorn --bind=0.0.0.0 --timeout 600 main:app
```

To:
```bash
gunicorn -w 1 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 main:app
```

### **Fix 2: Updated App Settings**
Added:
- `PYTHON_VERSION=3.11`
- `SCM_DO_BUILD_DURING_DEPLOYMENT=true`

### **Fix 3: Created Startup Script**
Added `startup.sh` with proper dependency installation and ASGI worker.

## 🚀 **Deployment Steps**

### **Step 1: Create New Package**
```bash
cd genie-api-server
./package.sh
```

### **Step 2: Redeploy to Azure**
```bash
./deploy-azure.sh
```

### **Step 3: Verify Deployment**
```bash
# Get your app URL
APP_URL=$(az webapp show --name genie-api-server --resource-group adia-lakeflow-test --query "defaultHostName" -o tsv)

# Test health endpoint
curl https://$APP_URL/health
```

## 🔧 **Alternative: Manual Fix**

If you want to fix the existing deployment manually:

### **Option 1: Update Startup Command via Azure CLI**
```bash
az webapp config set \
  --name genie-api-server \
  --resource-group adia-lakeflow-test \
  --startup-file "gunicorn -w 1 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 main:app"
```

### **Option 2: Update via Azure Portal**
1. Go to Azure Portal → App Services → genie-api-server
2. Go to Configuration → General settings
3. Set Startup Command to:
   ```
   gunicorn -w 1 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 main:app
   ```
4. Save and restart the app

## 🧪 **Testing**

After deployment, test these endpoints:

```bash
# Health check
curl https://your-app.azurewebsites.net/health

# Root endpoint
curl https://your-app.azurewebsites.net/

# Genie API endpoint
curl -X POST https://your-app.azurewebsites.net/api/2.0/genie/spaces/test/start-conversation \
  -H "Content-Type: application/json" \
  -d '{"content": "Hello"}'
```

## 📊 **Expected Response**

**Health Check:**
```json
{
  "status": "healthy",
  "service": "genie-api-server"
}
```

**Root Endpoint:**
```json
{
  "message": "Genie API Server is running"
}
```

**Genie API:**
```json
{
  "answer": "Hello! I received your message: 'Hello' in space test. This is a mock response from the Genie API server.",
  "sources": ["Mock Source 1", "Mock Source 2"],
  "confidence": 0.95
}
```

## 🔍 **Troubleshooting**

### **If Still Getting WSGI Errors:**
1. Check that `uvicorn[standard]` is in requirements.txt
2. Verify the startup command uses `UvicornWorker`
3. Check Azure App Service logs for dependency installation

### **If Getting Import Errors:**
1. Ensure all dependencies are in requirements.txt
2. Check that `SCM_DO_BUILD_DURING_DEPLOYMENT=true` is set
3. Verify Python version is 3.11

### **If Getting Port Errors:**
1. Ensure `WEBSITES_PORT=8000` is set
2. Check that the app binds to `0.0.0.0:8000`

## 🎯 **Key Points**

- **FastAPI requires ASGI**: Use `uvicorn.workers.UvicornWorker`
- **Gunicorn + UvicornWorker**: Best combination for production
- **Port Configuration**: Azure App Service uses PORT environment variable
- **CORS Enabled**: The API will work with Power BI custom visuals
