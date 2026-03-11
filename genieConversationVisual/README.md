# Genie Conversation Visual for Power BI

A Power BI custom visual that connects to Databricks via API and uses the Genie Conversation API to answer questions about your data.

## Features

- **Interactive Question Interface**: Users can type questions about their data in a clean, modern interface
- **Databricks Integration**: Connects to Databricks workspace to retrieve table metadata and schema information
- **Genie AI Integration**: Sends questions to the Genie Conversation API for intelligent responses
- **Real-time Results**: Displays answers with confidence scores and source information
- **Modern UI**: Beautiful gradient design with loading states and error handling
- **Responsive Design**: Works on different screen sizes with dark mode support
- **Configurable Styling**: Customizable fonts, colors, and formatting options

## Setup Instructions

### 1. Prerequisites

- Node.js (v14 or higher)
- Power BI Desktop
- Databricks workspace with API access
- Genie Conversation API access

### 2. Installation

1. Clone or download this repository
2. Navigate to the visual directory:
   ```bash
   cd GenieConversationVisual
   ```
3. Install dependencies:
   ```bash
   npm install
   ```

### 3. Development

To start the development server:
```bash
npm start
```

This will start the Power BI visual development server and provide a URL to test the visual.

### 4. Configuration

In Power BI Desktop, add the visual and configure the following settings in the Properties pane:

#### General Settings
- **Databricks Workspace URL**: Your Databricks workspace URL (e.g., `https://your-workspace.cloud.databricks.com` or `https://your-workspace.azuredatabricks.net`)
- **Databricks Personal Access Token**: Your Databricks personal access token (used for Genie API authentication)
- **Genie Space ID**: The UUID of the Genie space where you want to start conversations

#### Formatting Settings
- **Font Size**: Adjust the text size (default: 14px)
- **Font Family**: Choose the font family (default: Segoe UI)
- **Background Color**: Set the background color
- **Text Color**: Set the text color

### 5. Usage

1. Add the visual to your Power BI report
2. (Optional) Drag any measure or field into the "Values" field well to provide additional context
3. Configure the API settings in the Properties pane
4. Type your question about the data in the input field
5. Click "Ask Genie" or press Enter
6. View the AI-generated response with sources and confidence score

## API Integration Details

### Genie Conversation API
The visual sends questions to the Genie API using the start-conversation endpoint:
- **Endpoint**: `/api/2.0/genie/spaces/{space_id}/start-conversation`
- **Method**: POST
- **Authentication**: Bearer token (Databricks Personal Access Token)
- **Request Body**: `{ "content": "Your question here" }`

The visual sends the user's question directly to Genie without any additional context processing.

Expected response format:
```json
{
  "answer": "AI-generated response",
  "sources": ["source1", "source2"],
  "confidence": 0.95
}
```

## Building for Production

To package the visual for distribution:
```bash
npm run package
```

This creates a `.pbiviz` file that can be imported into Power BI.

## Troubleshooting

### Common Issues

1. **"Please configure all API settings"**: Make sure all four API settings are filled in the Properties pane
2. **Network errors**: Check that your Databricks workspace URL and Genie API URL are correct
3. **Authentication errors**: Verify your access tokens are valid and have the necessary permissions
4. **Visual not loading**: Ensure you're using a compatible version of Power BI Desktop

### Debug Mode

Enable browser developer tools to see console logs for debugging API calls and errors.

## Security Considerations

- Store API keys securely and never commit them to version control
- Use environment variables or secure configuration management in production
- Ensure your Databricks tokens have minimal required permissions
- Consider implementing token refresh mechanisms for long-running sessions

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For issues and questions:
1. Check the troubleshooting section above
2. Review the Power BI custom visuals documentation
3. Open an issue in this repository
