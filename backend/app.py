# Backend service: a tiny web API that returns some data.
import random

from fastapi import FastAPI

app = FastAPI()

@app.get("/health")
def health():
    # Used later by Kubernetes to check "is this app alive?"
    return {"status": "ok"}

@app.get("/data")
def data():
    # Pretend this is real data from a database
    return {"message": "Hello from the backend!", "lucky_number": random.randint(1, 100)}
