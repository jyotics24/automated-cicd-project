
# Import the Flask application to test its endpoints.
import pytest
from app.app import app


# Create a reusable test client for sending HTTP requests.
@pytest.fixture
def client():
    app.config["TESTING"] = True

    with app.test_client() as test_client:
        yield test_client


# Verify that the home endpoint returns a successful response.
def test_home_endpoint(client):
    response = client.get("/")

    assert response.status_code == 200
    assert response.json["status"] == "running"


# Verify that the health endpoint reports a healthy application.
def test_health_endpoint(client):
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json["status"] == "healthy"
    assert "timestamp" in response.json
