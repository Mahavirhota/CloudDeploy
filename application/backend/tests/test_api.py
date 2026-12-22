import os

# Use an isolated SQLite database for automated tests before importing app modules.
os.environ.setdefault("DATABASE_URL", "sqlite:///./test_clouddeploy.db")
os.environ.setdefault("ENVIRONMENT", "test")

import pytest
from fastapi.testclient import TestClient

from app.database import Base, engine
from app.main import app


@pytest.fixture(autouse=True)
def reset_db():
    Base.metadata.drop_all(bind=engine)
    Base.metadata.create_all(bind=engine)
    yield
    Base.metadata.drop_all(bind=engine)


@pytest.fixture
def client():
    with TestClient(app) as test_client:
        yield test_client


def test_root_and_probes(client):
    root_resp = client.get("/")
    assert root_resp.status_code == 200
    assert root_resp.json()["service"] == "CloudDeploy API"

    assert client.get("/health").json() == {"status": "healthy"}
    ready_resp = client.get("/ready")
    assert ready_resp.status_code == 200
    assert ready_resp.json()["database"] == "connected"

    metrics_resp = client.get("/metrics")
    assert metrics_resp.status_code == 200
    assert "http_requests_total" in metrics_resp.text


def test_items_crud_lifecycle(client):
    create_resp = client.post(
        "/api/v1/items",
        json={"name": "web-service", "description": "Primary API tier", "status": "active"},
    )
    assert create_resp.status_code == 201
    item = create_resp.json()
    item_id = item["id"]
    assert item["name"] == "web-service"

    list_resp = client.get("/api/v1/items")
    assert list_resp.status_code == 200
    assert len(list_resp.json()) == 1

    get_resp = client.get(f"/api/v1/items/{item_id}")
    assert get_resp.status_code == 200
    assert get_resp.json()["id"] == item_id

    update_resp = client.put(
        f"/api/v1/items/{item_id}",
        json={"description": "Updated API tier", "status": "inactive"},
    )
    assert update_resp.status_code == 200
    assert update_resp.json()["status"] == "inactive"
    assert update_resp.json()["description"] == "Updated API tier"

    delete_resp = client.delete(f"/api/v1/items/{item_id}")
    assert delete_resp.status_code == 204

    assert client.get(f"/api/v1/items/{item_id}").status_code == 404


def test_validation_and_missing_records(client):
    assert client.post("/api/v1/items", json={"name": ""}).status_code == 422
    bad_status = client.post("/api/v1/items", json={"name": "bad", "status": "unknown"})
    assert bad_status.status_code == 422
    assert client.put("/api/v1/items/999", json={"name": "ghost"}).status_code == 404
    assert client.delete("/api/v1/items/999").status_code == 404
