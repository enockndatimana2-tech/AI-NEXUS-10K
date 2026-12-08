import os
from pathlib import Path

os.environ["NEXUS_DB_PATH"] = "/tmp/ai-nexus-test.db"
os.environ["NEXUS_ADMIN_TOKEN"] = "test-admin-token"

from fastapi.testclient import TestClient
from app.main import app, init_db, DB_PATH


def setup_module():
    if DB_PATH.exists():
        DB_PATH.unlink()
    init_db()


def test_health():
    with TestClient(app) as client:
        response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"


def test_registry_requires_admin_token():
    with TestClient(app) as client:
        response = client.post("/api/v1/integrations", json={
            "name": "Example AI", "category": "assistant", "provider": "Example"
        })
    assert response.status_code == 401


def test_create_and_search_integration():
    payload = {
        "name": "Nexus Demo Provider",
        "description": "A test integration",
        "category": "assistant",
        "provider": "Nexus Labs",
        "status": "testing",
        "capabilities": ["chat", "summarize"]
    }
    with TestClient(app) as client:
        created = client.post(
            "/api/v1/integrations",
            json=payload,
            headers={"X-Admin-Token": "test-admin-token"},
        )
        assert created.status_code == 201
        item_id = created.json()["id"]
        found = client.get("/api/v1/integrations", params={"q": "Nexus Demo"})
        assert found.status_code == 200
        assert any(item["id"] == item_id for item in found.json())
        deleted = client.delete(
            f"/api/v1/integrations/{item_id}",
            headers={"X-Admin-Token": "test-admin-token"},
        )
        assert deleted.status_code == 204
