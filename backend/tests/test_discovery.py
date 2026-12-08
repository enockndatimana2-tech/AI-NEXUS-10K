from fastapi.testclient import TestClient
from app.main import app


def test_discovery_catalog_returns_reviewable_unverified_candidates():
    with TestClient(app) as client:
        response = client.get("/api/v1/discovery/candidates", params={"category": "vector-database"})
    assert response.status_code == 200
    body = response.json()
    assert body["count"] >= 2
    assert all(item["verification"] == "unverified" for item in body["items"])


def test_discovery_search_filters_candidates():
    with TestClient(app) as client:
        response = client.get("/api/v1/discovery/candidates", params={"q": "ollama"})
    assert response.status_code == 200
    assert [item["id"] for item in response.json()["items"]] == ["ollama"]


def test_discovery_import_requires_admin_and_stays_listed():
    with TestClient(app) as client:
        denied = client.post("/api/v1/discovery/import/ollama")
        allowed = client.post(
            "/api/v1/discovery/import/ollama",
            headers={"X-Admin-Token": "test-admin-token"},
        )
    assert denied.status_code == 401
    assert allowed.status_code == 200
    assert allowed.json()["status"] == "listed"
    assert allowed.json()["provider"] == "Ollama"


def test_discovery_import_rejects_unknown_candidate():
    with TestClient(app) as client:
        response = client.post(
            "/api/v1/discovery/import/not-a-real-tool",
            headers={"X-Admin-Token": "test-admin-token"},
        )
    assert response.status_code == 404
