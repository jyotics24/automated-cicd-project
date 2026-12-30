
# Import the Flask application to test its endpoints.
import pytest
from app.app import app


# Create a reusable test client for sending HTTP requests.
@pytest.fixture
def client():
    app.config["TESTING"] = True

    with app.test_client() as test_client:
        yield test_client


# Verify that the homepage returns the updated CloudDeploy dashboard.
def test_home_endpoint(client):
    response = client.get("/")

    # Confirm the homepage loads successfully.
    assert response.status_code == 200

    # Confirm Flask returns an HTML page.
    assert response.content_type.startswith("text/html")

    # Confirm the CloudDeploy dashboard is displayed.
    assert b"CloudDeploy" in response.data

    # Confirm the dashboard includes the project workflow.
    assert b"Jenkins" in response.data
    assert b"GitHub" in response.data
    assert b"Terraform" in response.data


# Verify that the health endpoint reports a healthy application.
def test_health_endpoint(client):
    response = client.get("/health")

    # Confirm the health endpoint returns HTTP 200.
    assert response.status_code == 200

    # Confirm the application status is healthy.
    assert response.json["status"] == "healthy"

    # Confirm the response includes a timestamp.
    assert "timestamp" in response.json
