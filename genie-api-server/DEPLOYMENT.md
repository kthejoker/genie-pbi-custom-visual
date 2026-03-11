# Google App Engine Deployment Guide

## Files Created

### app.yaml
Configuration file for Google App Engine deployment:
- **Runtime**: Python 3.11
- **Environment Variables**: 
  - `PYTHONUNBUFFERED=1` (for proper logging)
  - `PORT=8080` (App Engine standard port)
- **Scaling**: Automatic scaling (1-10 instances)
- **Entrypoint**: `uvicorn main:app --host 0.0.0.0 --port $PORT`

### requirements.txt
Python package dependencies:
- `fastapi==0.104.1` - Web framework
- `uvicorn[standard]==0.24.0` - ASGI server
- `pydantic==2.5.0` - Data validation
- `python-multipart==0.0.6` - Form data handling
- `requests==2.31.0` - HTTP client
- `gunicorn==21.2.0` - WSGI server (backup)

## Deployment Steps

### 1. Install Google Cloud CLI
```bash
# Install gcloud CLI
curl https://sdk.cloud.google.com | bash
exec -l $SHELL
gcloud init
```

### 2. Deploy to App Engine
```bash
# Navigate to the genie-api-server directory
cd genie-api-server

# Deploy the application
gcloud app deploy

# View the deployed application
gcloud app browse
```

### 3. Test the Deployment
```bash
# Get the app URL
gcloud app describe

# Test the health endpoint
curl https://your-project-id.appspot.com/health

# Test the conversation endpoint
curl -X POST "https://your-project-id.appspot.com/api/2.0/genie/spaces/test-space/start-conversation" \
     -H "Content-Type: application/json" \
     -d '{"content": "Hello from Power BI!"}'
```

## Configuration Details

### app.yaml Settings
- **Runtime**: Uses Python 3.11 for optimal performance
- **Scaling**: Automatically scales based on CPU utilization (60% target)
- **Security**: All requests use HTTPS (`secure: always`)
- **Port**: Uses App Engine's standard port 8080

### Environment Variables
- **PYTHONUNBUFFERED**: Ensures logs are immediately flushed
- **PORT**: Set by App Engine automatically

## Local Development vs Production

### Local Development
```bash
python main.py
# Runs on http://localhost:8000
```

### Production (App Engine)
```bash
gcloud app deploy
# Runs on https://your-project-id.appspot.com
```

## Monitoring

### View Logs
```bash
gcloud app logs tail -s default
```

### Check Status
```bash
gcloud app versions list
```

## Power BI Visual Configuration

Update your Power BI visual to use the deployed URL:
- **Databricks Workspace URL**: `https://your-project-id.appspot.com`
- **Genie Space ID**: Any test UUID (e.g., `test-space-123`)

## Troubleshooting

### Common Issues
1. **Port conflicts**: Ensure PORT environment variable is used
2. **Dependencies**: Check requirements.txt includes all needed packages
3. **Timeout**: App Engine has request timeout limits

### Debug Commands
```bash
# Check deployment status
gcloud app versions describe VERSION_ID

# View detailed logs
gcloud app logs read --severity=ERROR
```
