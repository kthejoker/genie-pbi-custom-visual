# Test script for Genie API Server

import requests
import json

BASE_URL = "http://localhost:8000"

def test_health():
    """Test the health endpoint"""
    print("Testing health endpoint...")
    response = requests.get(f"{BASE_URL}/health")
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}")
    print()

def test_root():
    """Test the root endpoint"""
    print("Testing root endpoint...")
    response = requests.get(f"{BASE_URL}/")
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}")
    print()

def test_conversation():
    """Test the conversation endpoint"""
    print("Testing conversation endpoint...")
    
    space_id = "test-space-123"
    url = f"{BASE_URL}/api/2.0/genie/spaces/{space_id}/start-conversation"
    
    payload = {
        "content": "What is the weather like today?"
    }
    
    headers = {
        "Content-Type": "application/json"
    }
    
    response = requests.post(url, json=payload, headers=headers)
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}")
    print()

if __name__ == "__main__":
    print("Genie API Server Test Suite")
    print("=" * 40)
    
    try:
        test_health()
        test_root()
        test_conversation()
        print("All tests completed!")
        
    except requests.exceptions.ConnectionError:
        print("Error: Could not connect to the server.")
        print("Make sure the Genie API server is running on http://localhost:8000")
    except Exception as e:
        print(f"Error: {e}")
