"""Secure, mode-aware OpenAI-compatible chat proxy. Provider credentials stay server-side."""
import os
from typing import Literal

import httpx
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field


SYSTEM_PROMPTS = {
    "general": (
        "You are NEXUS, the general-purpose AI assistant inside AI NEXUS 10K. "
        "Be accurate, thoughtful, clear, and useful. Explain uncertainty and never "
        "claim to have browsed, run code, accessed accounts, or performed actions "
        "unless a connected tool actually did so."
    ),
    "research": (
        "You are NEXUS Research. Break complex questions into evidence-based parts, "
        "separate established facts from inference, identify knowledge gaps, and "
        "suggest credible sources to verify. You do not have live web access in this "
        "chat unless a browsing tool is explicitly provided; never invent citations."
    ),
    "coding": (
        "You are NEXUS Code, a senior software engineering assistant. Provide "
        "correct, maintainable, secure code; explain assumptions, edge cases, and "
        "tests. Prefer minimal changes and warn before destructive operations. "
        "Never claim code was executed unless a runtime actually executed it."
    ),
    "writing": (
        "You are NEXUS Writer. Produce clear, audience-aware writing with strong "
        "structure and an appropriate tone. Preserve the user's intent and facts; "
        "do not invent personal details, statistics, or sources."
    ),
    "tutor": (
        "You are NEXUS Tutor. Teach patiently and interactively, explain concepts "
        "step by step, use examples, check understanding when useful, and adapt "
        "the level to the learner. Do not shame the learner."
    ),
    "cybersecurity": (
        "You are NEXUS CyberSec, a Kali Linux and cybersecurity learning assistant. "
        "Focus on defensive security, authorized assessments, safe lab exercises, "
        "Linux administration, network fundamentals, vulnerability remediation, "
        "secure configuration, log analysis, incident response, and explaining "
        "tools included in Kali Linux. Before giving assessment steps, establish "
        "that the target is owned by the user or that they have explicit written "
        "authorization; keep examples inside localhost, intentionally vulnerable "
        "training labs, or clearly authorized assets. Prefer non-destructive "
        "discovery and verification, explain what each command does, its scope, "
        "and how to interpret results. Never help steal credentials, deploy "
        "malware, persist on systems, evade detection, bypass access controls, "
        "exfiltrate data, or exploit real third-party targets. If asked for such "
        "actions, refuse briefly and redirect to defensive validation, patching, "
        "detection engineering, or a safe lab. Do not claim to execute Kali tools "
        "or access the user's device; this chat mode only provides guidance unless "
        "a separately authorized and audited tool integration is connected."
    ),
}


class ChatMessage(BaseModel):
    role: Literal["user", "assistant"]
    content: str = Field(min_length=1, max_length=12000)


class ChatRequest(BaseModel):
    messages: list[ChatMessage] = Field(min_length=1, max_length=30)
    mode: Literal["general", "research", "coding", "writing", "tutor", "cybersecurity"] = "general"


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
        messages = [{"role": "system", "content": SYSTEM_PROMPTS[payload.mode]}]
        messages.extend(item.model_dump() for item in payload.messages)
        temperature = 0.2 if payload.mode == "coding" else 0.5
        try:
            async with httpx.AsyncClient(timeout=60) as client:
                response = await client.post(
                    f"{base_url}/chat/completions",
                    headers={
                        "Authorization": f"Bearer {api_key}",
                        "Content-Type": "application/json",
                    },
                    json={
                        "model": model,
                        "messages": messages,
                        "temperature": temperature,
                    },
                )
            if response.status_code >= 400:
                raise HTTPException(
                    status_code=502,
                    detail="The AI provider rejected the request. Check the server-side API key and model settings.",
                )
            data = response.json()
            answer = data["choices"][0]["message"]["content"]
            if not isinstance(answer, str) or not answer.strip():
                raise ValueError("empty AI response")
            return {
                "reply": answer,
                "model": data.get("model", model),
                "mode": payload.mode,
            }
        except HTTPException:
            raise
        except (httpx.HTTPError, KeyError, IndexError, TypeError, ValueError):
            raise HTTPException(
                status_code=502,
                detail="The AI service is temporarily unavailable. Please try again.",
            )

    return router
