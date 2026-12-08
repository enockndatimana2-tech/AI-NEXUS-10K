import os
from uuid import uuid4

import pytest
from fastapi.testclient import TestClient

from app import chat_routes
from app.main import app


class FakeResponse:
    status_code = 200

    def json(self):
        return {
            "model": "test-model",
            "choices": [{"message": {"content": "NEXUS test reply"}}],
        }


class FakeAsyncClient:
    last_payload = None

    def __init__(self, *args, **kwargs):
        pass

    async def __aenter__(self):
        return self

    async def __aexit__(self, *args):
        return False

    async def post(self, url, headers=None, json=None):
        FakeAsyncClient.last_payload = json
        return FakeResponse()


@pytest.mark.parametrize(
    ("mode", "prompt_fragment"),
    [
        ("general", "general-purpose AI assistant"),
        ("research", "evidence-based"),
        ("coding", "software engineering"),
        ("writing", "audience-aware"),
        ("tutor", "Teach patiently"),
        ("cybersecurity", "Kali Linux and cybersecurity learning assistant"),
    ],
)
def test_authenticated_chat_uses_selected_ai_mode(monkeypatch, mode, prompt_fragment):
    monkeypatch.setenv("OPENAI_API_KEY", "test-provider-key")
    monkeypatch.setattr(chat_routes.httpx, "AsyncClient", FakeAsyncClient)
    email = f"chat-{uuid4().hex}@example.com"
    with TestClient(app) as client:
        registered = client.post(
            "/api/v1/auth/register",
            json={"email": email, "password": "safe-test-password-123"},
        )
        assert registered.status_code == 201
        token = registered.json()["access_token"]
        response = client.post(
            "/api/v1/chat",
            headers={"Authorization": f"Bearer {token}"},
            json={"mode": mode, "messages": [{"role": "user", "content": "Help me."}]},
        )
    assert response.status_code == 200
    assert response.json()["reply"] == "NEXUS test reply"
    assert response.json()["mode"] == mode
    assert prompt_fragment.lower() in FakeAsyncClient.last_payload["messages"][0]["content"].lower()


def test_chat_rejects_unknown_ai_mode():
    email = f"chat-invalid-{uuid4().hex}@example.com"
    with TestClient(app) as client:
        registered = client.post(
            "/api/v1/auth/register",
            json={"email": email, "password": "safe-test-password-123"},
        )
        token = registered.json()["access_token"]
        response = client.post(
            "/api/v1/chat",
            headers={"Authorization": f"Bearer {token}"},
            json={"mode": "unrestricted", "messages": [{"role": "user", "content": "Hello"}]},
        )
    assert response.status_code == 422
