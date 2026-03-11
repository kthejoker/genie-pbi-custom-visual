# Authentication Update - Genie API Key Removed

## 🔐 **Authentication Changes Made**

The Genie Conversation Visual has been updated to use a simplified authentication model that eliminates the need for a separate Genie API Key.

### ✅ **Changes Implemented**

#### **1. Removed Genie API Key Setting**
- **Capabilities.json**: Removed `genieApiKey` property from general settings
- **Settings.ts**: Removed `genieApiKey` from GeneralCardSettings class
- **Visual.ts**: Removed all references to `genieApiKey` variable
- **README.md**: Updated documentation to reflect new authentication model

#### **2. Updated Authentication Model**
- **Single Token**: Now uses Databricks Personal Access Token for both APIs
- **Bearer Token**: Databricks token is used as Bearer token for Genie API calls
- **Simplified Configuration**: Only 3 settings required instead of 4

#### **3. Updated Configuration Requirements**

**Before (4 settings):**
- Databricks Workspace URL
- Databricks Access Token  
- Genie API Key ❌ (removed)
- Genie API URL

**After (3 settings):**
- Databricks Workspace URL
- Databricks Personal Access Token ✅ (used for both APIs)
- Genie API URL

#### **4. Code Changes Made**

**Visual.ts Updates:**
- Removed `genieApiKey` variable declarations
- Updated `queryGenieAPI()` method to use Databricks token
- Updated configuration validation logic
- Enhanced debug logging for authentication flow
- Updated `enumerateObjectInstances()` method

**API Call Changes:**
```typescript
// Before
const response = await this.queryGenieAPI(genieApiUrl, genieApiKey, question, tables);

// After  
const response = await this.queryGenieAPI(genieApiUrl, databricksToken, question, tables);
```

**Authentication Header:**
```typescript
headers: {
    'Authorization': `Bearer ${token}`, // Uses Databricks token
    'Content-Type': 'application/json'
}
```

### 🎯 **Benefits**

1. **Simplified Setup**: Users only need one token instead of two
2. **Reduced Configuration**: Fewer settings to configure and manage
3. **Unified Authentication**: Single token for both Databricks and Genie APIs
4. **Better Security**: Fewer credentials to manage and rotate
5. **Easier Troubleshooting**: Single authentication point to debug

### 📦 **Updated Package**

The simplified visual package is available at:
```
dist/genieConversationVisual8665C7228F184560B2389A5385CA7F8B.1.0.0.1.pbiviz
```

### 🚀 **Usage Instructions**

1. **Configure Settings**: Only need to set 3 properties:
   - Databricks Workspace URL
   - Databricks Personal Access Token (used for both APIs)
   - Genie API URL

2. **Authentication**: The Databricks Personal Access Token will be used as a Bearer token for both:
   - Databricks Unity Catalog API calls
   - Genie Conversation API calls

3. **Debug Logging**: Enhanced debug logging shows authentication flow and API call details

### ⚠️ **Important Notes**

- **Token Permissions**: Ensure the Databricks Personal Access Token has permissions for both Databricks APIs and Genie API access
- **API Compatibility**: Verify that your Genie API accepts Databricks tokens as Bearer tokens
- **Security**: The token is used for both APIs, so ensure it has appropriate scopes for both services

The visual now has a cleaner, more streamlined authentication model that's easier to configure and maintain!
