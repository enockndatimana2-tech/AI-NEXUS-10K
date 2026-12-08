"""Secure OpenAI-compatible chat proxy. Provider credentials stay on the server."""
import os

import httpx
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field


class ChatMessage(BaseModel):
    role: str = Field(pattern="^(user|assistant)$")
    content: str = Field(min_length=1, max_length=12000)


class ChatRequest(BaseModel):
    messages: list[ChatMessage] = Field(min_length=1, max_length=30)


def _provider_failure(status_code: int) -> HTTPException:
    """Translate provider HTTP failures into safe, actionable client messages."""
    if status_code == 401:
        detail = "OpenAI rejected the server API key. Replace OPENAI_API_KEY in Railway with a valid, active API key."
    elif status_code == 403:
        detail = "The OpenAI project or API key does not have permission to use this model. Check project access and model permissions."
    elif status_code == 404:
        detail = "The configured AI model or API endpoint was not found. Check OPENAI_MODEL and OPENAI_BASE_URL in Railway."
    elif status_code == 429:
        detail = "The OpenAI account has reached a usage limit or is being rate limited. Check API billing, credits, and usage limits."
    elif status_code == 400:
        detail = "OpenAI rejected the chat request. Check that OPENAI_MODEL is a supported chat model."
    elif status_code >= 500:
        detail = "The OpenAI service is temporarily unavailable. Please try again later."
    else:
        detail = f"The AI provider rejected the request (HTTP {status_code}). Check the provider configuration."
    return HTTPException(status_code=502, detail=detail)


def create_chat_router(require_user):
    router = APIRouter(prefix="/api/v1/chat", tags=["chat"])

    @router.post("", dependencies=[Depends(require_user)])
    async def chat(payload: ChatRequest):
        api_key = os.getenv("OPENAI_API_KEY", "").strip()
        if not api_key:
            raise HTTPException(
                status_code=503,
                detail="AI chat is not configured yet. Add OPENAI_API_KEY to the backend service environment.",
            )
        model = os.getenv("OPENAI_MODEL", "gpt-4o-mini").strip()
        base_url = os.getenv("OPENAI_BASE_URL", "https://api.openai.com/v1").rstrip("/")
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
                raise _provider_failure(response.status_code)
            data = response.json()
            answer = data["choices"][0]["message"]["content"]
            if not isinstance(answer, str) or not answer.strip():
                raise ValueError("Provider returned an empty assistant message.")
            return {"reply": answer, "model": data.get("model", model)}
        except HTTPException:
            raise
        except httpx.TimeoutException:
            raise HTTPException(status_code=504, detail="The AI provider took too long to respond. Please try again.")
        except (httpx.HTTPError, KeyError, IndexError, TypeError, ValueError):
            raise HTTPException(status_code=502, detail="The AI service returned an invalid response or is temporarily unavailable.")

    return router
