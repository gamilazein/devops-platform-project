from fastapi.testclient import TestClient  # FastAPI's tool to call the app without starting a server
from app import app                        # the app object from frontend/app.py

client = TestClient(app)                   # a fake browser connected to the app


def test_health():
    response = client.get("/health")       # only /health: "/" needs the backend running
    assert response.status_code == 200     # must answer 200 (OK)