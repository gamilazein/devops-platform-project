# Frontend service: receives the user's request, then asks the backend for data.
import os

import httpx
from fastapi import FastAPI

app = FastAPI()

# Where is the backend? We read it from an environment variable,
# so the same code works on your laptop, in Docker, and in Kubernetes.
BACKEND_URL = os.getenv("BACKEND_URL", "http://localhost:8001")

@app.get("/health")
def health():
    return {"status": "ok"}

@app.get("/")
def home():
    response = httpx.get(f"{BACKEND_URL}/data", timeout=5)
    return {"frontend": "Hello from the frontend!", "backend_said": response.json()}
