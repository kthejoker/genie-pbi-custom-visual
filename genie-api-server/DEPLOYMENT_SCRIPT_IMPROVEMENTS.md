# Enhanced Azure Deployment Script - Test Scenarios

## ✅ **Script Improvements Made**

### 🔧 **Idempotent Resource Creation**
The script now handles existing resources gracefully:

1. **Resource Group**: Checks if exists before creating
2. **App Service Plan**: Checks if exists before creating  
3. **Web App**: Checks if exists before creating
4. **Deployment Package**: Auto-creates if missing

### 🛡️ **Enhanced Error Handling**
- Validates Azure CLI installation
- Checks Azure login status
- Validates configuration variables
- Error handling for each Azure CLI command
- Graceful failure with clear error messages

### 📦 **Automatic Package Management**
- Checks for `app.zip` before deployment
- Auto-runs `./package.sh` if package missing
- Validates package creation success

## 🧪 **Test Scenarios**

### **Scenario 1: Fresh Deployment**
```bash
# First run - creates all resources
./deploy-azure.sh
# Output: Creates RG, Plan, Web App, deploys code
```

### **Scenario 2: Update Deployment**
```bash
# Second run - updates existing resources
./deploy-azure.sh
# Output: Skips existing resources, updates app settings, redeploys code
```

### **Scenario 3: Missing Package**
```bash
# Run without app.zip
rm app.zip
./deploy-azure.sh
# Output: Auto-creates package, then deploys
```

### **Scenario 4: Partial Resources Exist**
```bash
# RG exists, Plan doesn't
az group create --name adia-lakeflow-test --location eastus
./deploy-azure.sh
# Output: Skips RG creation, creates Plan and Web App
```

## 🔍 **Error Handling Examples**

### **Missing Azure CLI**
```bash
# Without Azure CLI installed
./deploy-azure.sh
# Output: ❌ Azure CLI is not installed. Please install it first
```

### **Not Logged In**
```bash
# Without Azure login
az logout
./deploy-azure.sh
# Output: 🔐 Please log in to Azure CLI: (prompts for login)
```

### **Invalid Configuration**
```bash
# With empty variables
RESOURCE_GROUP="" ./deploy-azure.sh
# Output: ❌ Configuration error: Missing required variables
```

## 📊 **Success Output**
```
✅ Deployment completed successfully!
🌐 Your app is available at: https://genie-api-server.azurewebsites.net
🏥 Health check endpoint: https://genie-api-server.azurewebsites.net/health
🤖 Genie API endpoint: https://genie-api-server.azurewebsites.net/api/2.0/genie/spaces/{space_id}/start-conversation

📊 To view logs:
   az webapp log tail --name genie-api-server --resource-group adia-lakeflow-test

🔧 To update the app:
   Run this script again after making changes

🧪 Test your deployment:
   curl https://genie-api-server.azurewebsites.net/health
```

## 🚀 **Key Benefits**

1. **Idempotent**: Safe to run multiple times
2. **Robust**: Handles all error conditions
3. **User-Friendly**: Clear success/failure messages
4. **Self-Healing**: Auto-creates missing dependencies
5. **Production-Ready**: Comprehensive error handling
