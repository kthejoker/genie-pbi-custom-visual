# Azure App Service Deployment Guide

This guide explains how to deploy the Genie API Server to Azure App Service.

## Prerequisites

1. **Azure CLI** - Install from [Microsoft Docs](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli)
2. **Azure Subscription** - Active Azure subscription
3. **Python 3.11** - For local testing (optional)

## Quick Deployment

### Option 1: Automated Script (Recommended)

1. **Login to Azure:**
   ```bash
   az login
   ```

2. **Create deployment package:**
   ```bash
   cd genie-api-server
   zip -r app.zip . -x "*.git*" "*.DS_Store*" "deploy-azure.sh" "*.md"
   ```

3. **Run deployment script:**
   ```bash
   ./deploy-azure.sh
   ```

### Option 2: Manual Deployment

1. **Create Resource Group:**
   ```bash
   az group create --name genie-api-rg --location eastus
   ```

2. **Create App Service Plan:**
   ```bash
   az appservice plan create \
     --name genie-api-plan \
     --resource-group genie-api-rg \
     --location eastus \
     --sku B1 \
     --is-linux
   ```

3. **Create Web App:**
   ```bash
   az webapp create \
     --name genie-api-server \
     --resource-group genie-api-rg \
     --plan genie-api-plan \
     --runtime "PYTHON|3.11"
   ```

4. **Configure App Settings:**
   ```bash
   az webapp config appsettings set \
     --name genie-api-server \
     --resource-group genie-api-rg \
     --settings \
       PYTHONUNBUFFERED=1 \
       PORT=8000 \
       WEBSITES_PORT=8000
   ```

5. **Set Startup Command:**
   ```bash
   az webapp config set \
     --name genie-api-server \
     --resource-group genie-api-rg \
     --startup-file "python main.py"
   ```

6. **Deploy Application:**
   ```bash
   az webapp deployment source config-zip \
     --name genie-api-server \
     --resource-group genie-api-rg \
     --src app.zip
   ```

## Configuration Files

### web.config
- IIS configuration for Windows App Service (if needed)
- Configures Python execution and environment variables

### azure-app-service.yaml
- Configuration template for Azure App Service
- Includes scaling, logging, and health check settings

## Environment Variables

The following environment variables are automatically configured:

- `PYTHONUNBUFFERED=1` - Ensures proper logging
- `PORT=8000` - Application port
- `WEBSITES_PORT=8000` - Azure App Service port mapping

## Monitoring and Logs

### View Application Logs
```bash
az webapp log tail --name genie-api-server --resource-group genie-api-rg
```

### View Log Stream
```bash
az webapp log stream --name genie-api-server --resource-group genie-api-rg
```

### Download Logs
```bash
az webapp log download --name genie-api-server --resource-group genie-api-rg
```

## Health Check

Once deployed, test the health endpoint:

```bash
curl https://your-app-name.azurewebsites.net/health
```

Expected response:
```json
{
  "status": "healthy",
  "service": "genie-api-server"
}
```

## Scaling

### Manual Scaling
```bash
az appservice plan update \
  --name genie-api-plan \
  --resource-group genie-api-rg \
  --sku S1
```

### Auto-scaling (Premium plans)
```bash
az monitor autoscale create \
  --resource genie-api-plan \
  --resource-group genie-api-rg \
  --resource-type Microsoft.Web/serverfarms \
  --name genie-api-autoscale \
  --min-count 1 \
  --max-count 10 \
  --count 2
```

## Custom Domain (Optional)

1. **Add custom domain:**
   ```bash
   az webapp config hostname add \
     --webapp-name genie-api-server \
     --resource-group genie-api-rg \
     --hostname api.yourdomain.com
   ```

2. **Configure SSL certificate** (if using custom domain)

## Troubleshooting

### Common Issues

1. **Application not starting:**
   - Check logs: `az webapp log tail --name genie-api-server --resource-group genie-api-rg`
   - Verify startup command: `python main.py`
   - Check Python version compatibility

2. **Port binding issues:**
   - Ensure `PORT` environment variable is set
   - Verify `WEBSITES_PORT=8000` is configured

3. **Module import errors:**
   - Check `requirements.txt` includes all dependencies
   - Verify Python version matches runtime

### Debug Commands

```bash
# Check app status
az webapp show --name genie-api-server --resource-group genie-api-rg

# Check app settings
az webapp config appsettings list --name genie-api-server --resource-group genie-api-rg

# Check deployment status
az webapp deployment list --name genie-api-server --resource-group genie-api-rg
```

## Cost Optimization

- **Development:** Use B1 (Basic) tier (~$13/month)
- **Production:** Use S1 (Standard) tier (~$73/month) for better performance
- **High Traffic:** Consider P1V2 (Premium) tier for auto-scaling

## Security Considerations

1. **HTTPS:** Always use HTTPS in production
2. **Authentication:** Consider adding API key authentication
3. **CORS:** Configure CORS for your Power BI visual domain
4. **Rate Limiting:** Implement rate limiting for production use

## Updates and Maintenance

### Deploy Updates
1. Make changes to your code
2. Create new zip package: `zip -r app.zip . -x "*.git*"`
3. Deploy: `az webapp deployment source config-zip --name genie-api-server --resource-group genie-api-rg --src app.zip`

### Backup
```bash
az webapp config backup create \
  --resource-group genie-api-rg \
  --webapp-name genie-api-server \
  --backup-name backup-$(date +%Y%m%d)
```
