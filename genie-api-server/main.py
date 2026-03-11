from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional, List, Any
import uvicorn
import os
import requests
import json
import time

app = FastAPI(
    title="Genie API Server",
    description="A simple FastAPI server for Genie conversation API",
    version="1.0.0"
)

# Add CORS middleware to allow all origins
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allows all origins
    allow_credentials=True,
    allow_methods=["*"],  # Allows all methods
    allow_headers=["*"],  # Allows all headers
)

class ConversationRequest(BaseModel):
    content: str
    workspace_url: str
    space_id: str
    aad_token: Optional[str] = None

class ConversationResponse(BaseModel):
    description: str
    data: List[dict]

@app.get("/")
async def root():
    return {"message": "Genie API Server is running"}

@app.get("/health")
async def health_check():
    return {"status": "healthy", "service": "genie-api-server"}

@app.post("/genie")
async def start_conversation(request: ConversationRequest):
    """
    Start a new conversation with Genie AI and poll for completion
    
    Args:
        request: The conversation request containing content, workspace_url, and space_id
    
    Returns:
        ConversationResponse: The AI-generated response from Databricks Genie
    """
    try:
        # Use env var; set GENIE_API_TOKEN in deployment (never commit real tokens)
        token = os.environ.get("GENIE_API_TOKEN")
        if not token:
            raise HTTPException(status_code=500, detail="GENIE_API_TOKEN not configured")
        
        # Get workspace URL and space ID from request body
        workspace_url = request.workspace_url
        space_id = request.space_id
        aad_token = request.aad_token
        
        print(f"AAD Token received: {'Yes' if aad_token else 'No'}")
        if aad_token:
            print(f"AAD Token length: {len(aad_token)} characters")
        
        if not workspace_url or not space_id:
            raise HTTPException(status_code=400, detail="workspace_url and space_id are required")
     
        headers = {
            "Authorization": f"Bearer {aad_token}",
            "Content-Type": "application/json"
        }
        
        # Step 1: Start conversation
        start_conversation_url = f"{workspace_url}/api/2.0/genie/spaces/{space_id}/start-conversation"
        start_response = requests.post(
            start_conversation_url,
            headers=headers,
            json={
                "content": request.content
            }
        )
        
        if start_response.status_code != 200:
            raise HTTPException(status_code=start_response.status_code, 
                             detail=f"Error starting conversation: {start_response.text}")
            
        start_data = start_response.json()
        
        # Extract conversation_id and message_id from the response
        conversation_id = start_data.get("conversation_id")
        message_id = start_data.get("message_id")
        
        if not conversation_id or not message_id:
            raise HTTPException(status_code=500, detail="Failed to get conversation_id or message_id from start-conversation response")
        
        # Step 2: Poll message status until COMPLETED
        max_polls = 30  # Maximum number of polls (30 seconds with 1 second intervals)
        poll_count = 0
        
        while poll_count < max_polls:
            poll_url = f"{workspace_url}/api/2.0/genie/spaces/{space_id}/conversations/{conversation_id}/messages/{message_id}"
            poll_response = requests.get(poll_url, headers=headers)
            
            if poll_response.status_code != 200:
                raise HTTPException(status_code=poll_response.status_code, 
                                 detail=f"Error polling message: {poll_response.text}")
            
            poll_data = poll_response.json()
            status = poll_data.get("status")
            if status == "COMPLETED":
                break  # End polling when status is COMPLETED</edit>

            elif status == "FAILED":
                raise HTTPException(status_code=500, detail="Genie conversation failed")
            
            # Wait before next poll
            time.sleep(1)
            poll_count += 1

        #description = poll_data.get("description")
        attachments = poll_data.get("attachments", [])
        print("Attachments found", attachments)
        if attachments and len(attachments) > 0:
            attachment_id = attachments[0].get("attachment_id")
            description = attachments[0].get("query").get("description")
            print("Attachment ID found", attachment_id, description)
            if attachment_id:
                print("Attachment ID found", attachment_id)
                query_result_url = f"{workspace_url}/api/2.0/genie/spaces/{space_id}/conversations/{conversation_id}/messages/{message_id}/attachments/{attachment_id}/query-result"
                query_result_response = requests.get(query_result_url, headers=headers)
                
                if query_result_response.status_code == 200:
                    query_result_data = query_result_response.json()
                    print(query_result_data)
                    # Extract schema and data from query result
                    schema = query_result_data["statement_response"]["manifest"]["schema"]["columns"]
                    data_array = query_result_data["statement_response"]["result"]["data_array"]
                    
                    # Convert each row into a dictionary using column names as keys
                    formatted_rows = []
                    for row in data_array:
                        row_dict = {}
                        for i, value in enumerate(row):
                            column_name = schema[i]["name"]
                            row_dict[column_name] = value
                        formatted_rows.append(row_dict)
                    # Use the description from the attachment or provide a fallback
                    description_text = description if description else "Query executed successfully"
                    data = formatted_rows
                else:
                    raise HTTPException(status_code=query_result_response.status_code, 
                                     detail=f"Error getting query result: {query_result_response.text}")
                
                return ConversationResponse(description=description_text, data=data)
        
        # If we've exceeded max polls, return timeout error
        raise HTTPException(status_code=408, detail="Genie conversation timed out")
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error processing conversation: {str(e)}")

if __name__ == "__main__":
    # Get port from environment variable (for Azure App Service)
    port = int(os.environ.get("PORT", 8000))
    uvicorn.run(app, host="0.0.0.0", port=port)

# For Azure App Service deployment
# The app will be served by Gunicorn with UvicornWorker


