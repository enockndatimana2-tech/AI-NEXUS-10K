from fastapi.testclient import TestClient
from app.main import app


def test_plugin_catalog_install_settings_and_uninstall():
    with TestClient(app) as client:
        registered = client.post("/api/v1/auth/register", json={
            "email": "plugin-platform-test@example.com",
            "password": "safe-test-password-123",
        })
        assert registered.status_code == 201
        token = registered.json()["access_token"]
        headers = {"Authorization": f"Bearer {token}"}

        catalog = client.get("/api/v1/plugins", headers=headers)
        assert catalog.status_code == 200
        body = catalog.json()
        assert body["catalog_capacity"] == 10000
        assert body["catalog_count"] >= 15
        assert any(item["id"] == "nexus_chat" for item in body["items"])

        created = client.post("/api/v1/plugins/catalog", headers={"X-Admin-Token": "ci-test-admin-token"}, json={
            "id": "custom_demo_plugin",
            "name": "Custom Demo Plugin",
            "category": "Testing",
            "provider": "AI NEXUS",
            "description": "A test plugin created through the admin catalog API.",
            "capabilities": ["demo"],
            "adapter_status": "planned",
            "connection_required": False,
        })
        assert created.status_code == 201
        assert created.json()["id"] == "custom_demo_plugin"

        installed = client.post("/api/v1/plugins/web_search/install", headers=headers)
        assert installed.status_code == 201
        assert installed.json()["installed"] is True
        assert installed.json()["connection_required"] is True

        updated = client.patch("/api/v1/plugins/web_search/settings", headers=headers,
            json={"enabled": False, "settings": {"safe_search": True, "region": "RW"}})
        assert updated.status_code == 200
        assert updated.json()["enabled"] is False
        assert updated.json()["settings"]["region"] == "RW"

        secret = client.patch("/api/v1/plugins/web_search/settings", headers=headers,
            json={"settings": {"api_key": "must-not-be-saved"}})
        assert secret.status_code == 422

        installed_only = client.get("/api/v1/plugins?installed_only=true", headers=headers)
        assert installed_only.status_code == 200
        assert [item["id"] for item in installed_only.json()["items"]] == ["web_search"]

        removed = client.delete("/api/v1/plugins/web_search/install", headers=headers)
        assert removed.status_code == 200
        assert removed.json()["installed"] is False
