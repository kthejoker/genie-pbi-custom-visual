# CORS Configuration for Genie API Server

## ✅ **CORS Middleware Added**

The FastAPI application now includes CORS (Cross-Origin Resource Sharing) middleware to allow requests from any origin, which is essential for Power BI custom visuals.

### 🔧 **Configuration Details**

```python
from fastapi.middleware.cors import CORSMiddleware

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allows all origins
    allow_credentials=True,
    allow_methods=["*"],  # Allows all methods
    allow_headers=["*"],  # Allows all headers
)
```

### 🎯 **What This Enables**

1. **Power BI Integration**: Allows Power BI custom visuals to make requests to the API
2. **Cross-Origin Requests**: Enables browser-based applications to call the API
3. **Development Testing**: Allows testing from localhost and various domains
4. **Flexible Headers**: Accepts any headers sent by clients

### 🛡️ **Security Considerations**

**Current Configuration (Development/Testing)**:
- `allow_origins=["*"]` - Allows requests from any domain
- `allow_credentials=True` - Allows cookies and authentication headers
- `allow_methods=["*"]` - Allows all HTTP methods
- `allow_headers=["*"]` - Allows all headers

**For Production, consider restricting origins**:
```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "https://app.powerbi.com",
        "https://app.powerbi.us", 
        "https://app.powerbi.cn",
        "https://your-custom-domain.com"
    ],
    allow_credentials=True,
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)
```

### 🧪 **Testing CORS**

You can test CORS functionality with curl:

```bash
# Test preflight request
curl -X OPTIONS \
  -H "Origin: https://app.powerbi.com" \
  -H "Access-Control-Request-Method: POST" \
  -H "Access-Control-Request-Headers: Content-Type" \
  https://your-api-url.azurewebsites.net/api/2.0/genie/spaces/test/start-conversation

# Test actual request
curl -X POST \
  -H "Origin: https://app.powerbi.com" \
  -H "Content-Type: application/json" \
  -d '{"content": "test message"}' \
  https://your-api-url.azurewebsites.net/api/2.0/genie/spaces/test/start-conversation
```

### 📊 **Expected CORS Headers**

The API will now return these CORS headers:

```
Access-Control-Allow-Origin: *
Access-Control-Allow-Credentials: true
Access-Control-Allow-Methods: *
Access-Control-Allow-Headers: *
```

### 🔄 **Power BI Visual Integration**

With CORS enabled, your Power BI visual can now successfully make requests to the API:

```typescript
// This will now work from Power BI
const response = await fetch(`${apiUrl}/api/2.0/genie/spaces/${spaceId}/start-conversation`, {
    method: 'POST',
    headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
    },
    body: JSON.stringify({ content: question })
});
```

### 🚀 **Deployment Impact**

The CORS middleware is automatically included when you deploy to Azure App Service. No additional configuration is needed - it will work immediately after deployment.

### 🔍 **Troubleshooting**

If you encounter CORS issues:

1. **Check Browser Console**: Look for CORS error messages
2. **Verify Headers**: Ensure the API returns proper CORS headers
3. **Test with curl**: Use the curl commands above to test
4. **Check Origin**: Verify the requesting origin is allowed

### 📝 **Next Steps**

1. Deploy the updated API to Azure App Service
2. Test the Power BI visual with the new CORS-enabled API
3. Consider restricting origins for production use
4. Monitor CORS-related errors in application logs
