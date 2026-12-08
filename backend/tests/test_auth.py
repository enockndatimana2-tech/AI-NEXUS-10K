from fastapi.testclient import TestClient
from app.main import app


def test_email_registration_login_and_profile():
    email = "nexus-auth-test@example.com"
    password = "safe-test-password-123"
    with TestClient(app) as client:
        registered = client.post("/api/v1/auth/register", json={"email": email, "password": password})
        assert registered.status_code == 201
        token = registered.json()["access_token"]
        assert registered.json()["user"]["email"] == email
        profile = client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {token}"})
        assert profile.status_code == 200
        assert profile.json()["email"] == email
        login = client.post("/api/v1/auth/login", json={"email": email, "password": password})
        assert login.status_code == 200
        assert login.json()["token_type"] == "bearer"


def test_auth_rejects_duplicate_accounts_bad_password_and_missing_token():
    email = "nexus-auth-duplicate@example.com"
    with TestClient(app) as client:
        first = client.post("/api/v1/auth/register", json={"email": email, "password": "safe-test-password-123"})
        duplicate = client.post("/api/v1/auth/register", json={"email": email, "password": "safe-test-password-123"})
        wrong = client.post("/api/v1/auth/login", json={"email": email, "password": "incorrect-password"})
        no_token = client.get("/api/v1/auth/me")
    assert first.status_code == 201
    assert duplicate.status_code == 409
    assert wrong.status_code == 401
    assert no_token.status_code == 401


def test_authenticated_usage_events_and_admin_analytics():
    email = "nexus-analytics-test@example.com"
    with TestClient(app) as client:
        registered = client.post("/api/v1/auth/register", json={"email": email, "password": "safe-test-password-123"})
        token = registered.json()["access_token"]
        event = client.post("/api/v1/events?event_type=dashboard.opened", headers={"Authorization": f"Bearer {token}"})
        denied = client.get("/api/v1/admin/analytics")
        allowed = client.get("/api/v1/admin/analytics", headers={"X-Admin-Token": "test-admin-token"})
    assert event.status_code == 202
    assert denied.status_code == 401
    assert allowed.status_code == 200
    assert allowed.json()["users"] >= 1
    assert allowed.json()["events"] >= 1


def test_ai_chat_requires_a_signed_in_user():
    with TestClient(app) as client:
        response = client.post("/api/v1/chat", json={"messages": [{"role": "user", "content": "Hello"}]})
    assert response.status_code == 401
