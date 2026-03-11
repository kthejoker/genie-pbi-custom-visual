# Genie API Server

A simple FastAPI server that provides a mock implementation of the Genie conversation API.

## Features

- **FastAPI Framework**: Modern, fast web framework for building APIs
- **Mock Genie Endpoint**: Simulates the `/api/2.0/genie/spaces/{space_id}/start-conversation` endpoint
- **Health Check**: Basic health monitoring endpoint
- **Pydantic Models**: Type-safe request/response models

## API Endpoints

### Health Check
- **GET** `/health` - Returns server health status

### Root
- **GET** `/` - Returns basic server information

### Genie Conversation
- **POST** `/api/2.0/genie/spaces/{space_id}/start-conversation`
  - **Request Body**: `{ "content": "Your question here" }`
  - **Response**: 
    ```json
    {
      "answer": "AI-generated response",
      "sources": ["Source 1", "Source 2"],
      "confidence": 0.95
    }
    ```

## Setup

1. **Install Dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

2. **Run the Server**:
   ```bash
   python main.py
   ```

3. **Access the API**:
   - Server runs on `http://localhost:8000`
   - Interactive API docs: `http://localhost:8000/docs`
   - Alternative docs: `http://localhost:8000/redoc`

## Testing

You can test the API using curl:

```bash
# Health check
curl http://localhost:8000/health

# Start conversation
curl -X POST "http://localhost:8000/api/2.0/genie/spaces/test-space-id/start-conversation" \
     -H "Content-Type: application/json" \
     -d '{"content": "What is the weather like?"}'
```

## Configuration

- **Host**: `0.0.0.0` (accessible from all interfaces)
- **Port**: `8000`
- **Auto-reload**: Enabled for development

## Development

This is a mock server for testing the Power BI visual. In production, this would connect to the actual Genie AI service.
