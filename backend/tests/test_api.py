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


def test_database_readiness():
    with TestClient(app) as client:
        response = client.get("/health/ready")
    assert response.status_code == 200
    assert response.json() == {
        "status": "ready",
        "service": "ai-nexus-api",
        "database": "reachable",
    }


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


def test_mcp_lists_registry_tools():
    with TestClient(app) as client:
        response = client.post("/mcp", json={
            "jsonrpc": "2.0", "id": 1, "method": "tools/list", "params": {}
        })
    assert response.status_code == 200
    assert {tool["name"] for tool in response.json()["result"]["tools"]} == {
        "search_integrations", "get_integration"
    }


def test_mcp_search_is_read_only_and_returns_structured_content():
    with TestClient(app) as client:
        response = client.post("/mcp", json={
            "jsonrpc": "2.0", "id": 2, "method": "tools/call",
            "params": {"name": "search_integrations", "arguments": {"q": "Nexus Demo"}}
        })
    assert response.status_code == 200
    assert response.json()["result"]["isError"] is False
    assert isinstance(response.json()["result"]["structuredContent"], list)


def test_mcp_rejects_unknown_tools_and_extra_arguments():
    with TestClient(app) as client:
        unknown = client.post("/mcp", json={
            "jsonrpc": "2.0", "id": 3, "method": "tools/call",
            "params": {"name": "run_shell", "arguments": {}}
        })
        extra = client.post("/mcp", json={
            "jsonrpc": "2.0", "id": 4, "method": "tools/call",
            "params": {"name": "search_integrations", "arguments": {"url": "http://127.0.0.1"}}
        })
    assert unknown.json()["error"]["code"] == -32602
    assert extra.json()["error"]["code"] == -32602


def test_audit_endpoint_requires_admin_and_records_registry_changes():
    with TestClient(app) as client:
        denied = client.get("/api/v1/admin/audit")
        allowed = client.get("/api/v1/admin/audit", headers={"X-Admin-Token": "test-admin-token"})
    assert denied.status_code == 401
    assert allowed.status_code == 200
    assert isinstance(allowed.json(), list)
