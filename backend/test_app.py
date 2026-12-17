from fastapi.testclient import TestClient  # FastAPI's tool to call the app without starting a server
from app import app                        # the app object from backend/app.py

client = TestClient(app)                   # a fake browser connected to the app


def test_health():
    response = client.get("/health")       # call /health
    assert response.status_code == 200     # must answer 200 (OK)


def test_data():
    response = client.get("/data")         # call /data
    assert response.status_code == 200     # must answer 200
    assert "lucky_number" in response.json()  # the JSON must contain lucky_number