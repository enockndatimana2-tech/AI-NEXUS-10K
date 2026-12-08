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


def create_chat_router(require_user):
    router = APIRouter(prefix="/api/v1/chat", tags=["chat"])

    @router.post("", dependencies=[Depends(require_user)])
    async def chat(payload: ChatRequest):
        api_key = os.getenv("OPENAI_API_KEY", "").strip()
        if not api_key:
            raise HTTPException(status_code=503, detail="AI chat is not configured yet. Add OPENAI_API_KEY to the backend service environment.")
        model = os.getenv("OPENAI_MODEL", "gpt-4o-mini")
        base_url = os.getenv("OPENAI_BASE_URL", "https://api.openai.com/v1").rstrip("/")
        messages = [{"role": "system", "content": "You are NEXUS, the helpful AI assistant inside AI NEXUS 10K. Be accurate, clear, safe, and concise. Never claim to have performed actions you have not performed."}]
        messages.extend(item.model_dump() for item in payload.messages)
        try:
            async with httpx.AsyncClient(timeout=60) as client:
                response = await client.post(
                    f"{base_url}/chat/completions",
                    headers={"Authorization": f"Bearer {api_key}", "Content-Type": "application/json"},
                    json={"model": model, "messages": messages, "temperature": 0.6},
                )
            if response.status_code >= 400:
                raise HTTPException(status_code=502, detail="The AI provider rejected the request. Check the server-side API key and model settings.")
            data = response.json()
            answer = data["choices"][0]["message"]["content"]
            return {"reply": answer, "model": data.get("model", model)}
        except HTTPException:
            raise
        except (httpx.HTTPError, KeyError, IndexError, TypeError, ValueError):
            raise HTTPException(status_code=502, detail="The AI service is temporarily unavailable. Please try again.")

    return router
