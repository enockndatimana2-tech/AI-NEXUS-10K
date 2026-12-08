"""Secure OpenAI-compatible chat proxy for OpenAI or Groq. Provider credentials stay server-side."""
import os

import httpx
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field


class ChatMessage(BaseModel):
    role: str = Field(pattern="^(user|assistant)$")
    content: str = Field(min_length=1, max_length=12000)


class ChatRequest(BaseModel):
    messages: list[ChatMessage] = Field(min_length=1, max_length=30)


def _provider_failure(status_code: int, provider: str) -> HTTPException:
    """Translate provider HTTP failures into safe, actionable client messages."""
    label = "Groq" if provider == "groq" else "OpenAI"
    if status_code == 401:
        detail = f"{label} rejected the server API key. Check the provider key in Railway."
    elif status_code == 403:
        detail = f"{label} denied access to this model. Check model availability and account permissions."
    elif status_code == 404:
        detail = f"The configured {label} model or API endpoint was not found. Check the provider model setting."
    elif status_code == 429:
        detail = f"{label} free usage or rate limit has been reached. Wait for the limit to reset or check the provider limits page."
    elif status_code == 400:
        detail = f"{label} rejected the chat request. Check that the configured model supports chat completions."
    elif status_code >= 500:
        detail = f"{label} is temporarily unavailable. Please try again later."
    else:
        detail = f"The AI provider rejected the request (HTTP {status_code}). Check the provider configuration."
    return HTTPException(status_code=502, detail=detail)


def create_chat_router(require_user):
    router = APIRouter(prefix="/api/v1/chat", tags=["chat"])

    @router.post("", dependencies=[Depends(require_user)])
    async def chat(payload: ChatRequest):
        provider = os.getenv("AI_PROVIDER", "openai").strip().lower()
        if provider not in {"openai", "groq"}:
            raise HTTPException(status_code=503, detail="Unsupported AI_PROVIDER. Choose 'openai' or 'groq'.")

        if provider == "groq":
            api_key = os.getenv("GROQ_API_KEY", "").strip()
            base_url = os.getenv("GROQ_BASE_URL", "https://api.groq.com/openai/v1").rstrip("/")
            model = os.getenv("GROQ_MODEL", "openai/gpt-oss-20b").strip()
            key_name = "GROQ_API_KEY"
        else:
            api_key = os.getenv("OPENAI_API_KEY", "").strip()
            base_url = os.getenv("OPENAI_BASE_URL", "https://api.openai.com/v1").rstrip("/")
            model = os.getenv("OPENAI_MODEL", "gpt-4o-mini").strip()
            key_name = "OPENAI_API_KEY"

        if not api_key:
            raise HTTPException(
                status_code=503,
                detail=f"AI chat is not configured. Add {key_name} to the Railway backend service variables.",
            )

        messages = [{
            "role": "system",
            "content": "You are NEXUS, the helpful AI assistant inside AI NEXUS 10K. Be accurate, clear, safe, and concise. Never claim to have performed actions you have not performed.",
        }]
        messages.extend(item.model_dump() for item in payload.messages)
        try:
            async with httpx.AsyncClient(timeout=60) as client:
                response = await client.post(
                    f"{base_url}/chat/completions",
                    headers={
                        "Authorization": f"Bearer {api_key}",
                        "Content-Type": "application/json",
                    },
                    json={"model": model, "messages": messages, "temperature": 0.6},
                )
            if response.status_code >= 400:
                raise _provider_failure(response.status_code, provider)
            data = response.json()
            answer = data["choices"][0]["message"]["content"]
            if not isinstance(answer, str) or not answer.strip():
                raise ValueError("Provider returned an empty assistant message.")
            return {"reply": answer, "model": data.get("model", model), "provider": provider}
        except HTTPException:
            raise
        except httpx.TimeoutException:
            raise HTTPException(status_code=504, detail="The AI provider took too long to respond. Please try again.")
        except (httpx.HTTPError, KeyError, IndexError, TypeError, ValueError):
            raise HTTPException(status_code=502, detail="The AI service returned an invalid response or is temporarily unavailable.")

    return router
