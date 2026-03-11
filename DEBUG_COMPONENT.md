# Debug Component Added to Genie Conversation Visual

## 🐛 **Debug Component Features**

A comprehensive debugging component has been temporarily added to the Genie Conversation Visual to help with troubleshooting and development.

### **Debug Component Location**
- **Position**: Fixed overlay in top-right corner
- **Style**: Terminal-like appearance with green text on black background
- **Size**: 400px wide, max 500px height

### **Debug Features**

#### **1. Real-time Event Logging**
- **Constructor Events**: Logs when the visual is initialized
- **Power BI Services**: Tracks initialization of host, selection manager, color palette, tooltip service
- **UI Creation**: Logs creation of all UI components
- **Event Listeners**: Tracks input changes, key presses, button clicks
- **Data Updates**: Logs when data is received or updated
- **Question Processing**: Detailed logging of the question handling flow

#### **2. Interactive Debug Controls**
- **Toggle Button**: Show/hide debug log content
- **Clear Button**: Clear all debug entries
- **Auto-scroll**: Automatically scrolls to latest entries

#### **3. Detailed Information Logged**
- **Timestamps**: All entries include precise timestamps
- **Event Data**: Contextual data for each event (question length, processing state, etc.)
- **Configuration Status**: Tracks API configuration completeness
- **Data Context**: Logs data table information when available
- **Error States**: Captures and logs error conditions

#### **4. Console Integration**
- **Dual Logging**: All debug messages also appear in browser console
- **Prefixed Messages**: Console messages prefixed with `[Genie Debug]`
- **Structured Data**: Objects and arrays logged with proper formatting

### **Debug Log Examples**

```
[2024-01-15T10:30:45.123Z] Constructor called
[2024-01-15T10:30:45.125Z] Power BI services initialized
[2024-01-15T10:30:45.130Z] Creating UI components
[2024-01-15T10:30:45.135Z] UI components created successfully
[2024-01-15T10:30:45.140Z] Setting up event listeners
[2024-01-15T10:30:45.145Z] Debug component created
[2024-01-15T10:30:50.200Z] Question input changed
[2024-01-15T10:30:52.300Z] Ask button clicked
[2024-01-15T10:30:52.305Z] handleAskQuestion called
[2024-01-15T10:30:52.310Z] Starting question processing
[2024-01-15T10:30:52.315Z] Configuration retrieved
```

### **How to Use**

1. **Import the Visual**: Load the `.pbiviz` file into Power BI Desktop
2. **Debug Panel**: The debug panel will appear automatically in the top-right corner
3. **Monitor Events**: Watch real-time logging of all visual events
4. **Toggle Visibility**: Use the "Hide/Show" button to minimize the debug panel
5. **Clear Logs**: Use the "Clear" button to reset the debug log
6. **Console Access**: Check browser developer tools for additional console logging

### **Temporary Nature**

This debug component is designed to be **temporary** and should be removed before production deployment. To disable:

1. Set `debugEnabled: boolean = false` in the visual.ts file
2. Or remove the debug component creation and logging calls
3. Rebuild the package

### **Benefits for Development**

- **Issue Identification**: Quickly identify where problems occur in the visual lifecycle
- **Performance Monitoring**: Track timing of operations and identify bottlenecks
- **User Interaction Tracking**: See exactly how users interact with the visual
- **Configuration Validation**: Verify API settings are properly loaded
- **Data Flow Analysis**: Understand how data flows through the visual

The debug component provides comprehensive visibility into the visual's operation, making it much easier to troubleshoot issues and optimize performance during development.
