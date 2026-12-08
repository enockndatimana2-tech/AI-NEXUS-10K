"""Read-only Model Context Protocol gateway for the AI NEXUS registry.

This gateway exposes registry search and lookup as MCP tools. It deliberately
does not execute arbitrary provider URLs or accept provider credentials.
"""
import json
from typing import Callable

from fastapi import APIRouter, Body
from fastapi.responses import JSONResponse


def create_mcp_router(search_integrations: Callable, get_integration: Callable) -> APIRouter:
    router = APIRouter()

    @router.post("/mcp")
    def handle_mcp(payload: dict = Body(...)):
        request_id = payload.get("id")
        method = payload.get("method")
        params = payload.get("params") or {}

        def error(code: int, message: str, http_status: int = 200):
            return JSONResponse(
                status_code=http_status,
                content={"jsonrpc": "2.0", "id": request_id, "error": {"code": code, "message": message}},
            )

        def result(value):
            return JSONResponse(content={"jsonrpc": "2.0", "id": request_id, "result": value})

        if payload.get("jsonrpc") != "2.0" or not isinstance(method, str):
            return error(-32600, "Invalid JSON-RPC request.")

        # MCP notifications have no id and must not receive a JSON-RPC response.
        if request_id is None and method.startswith("notifications/"):
            return JSONResponse(status_code=202, content=None)

        if method == "initialize":
            return result({
                "protocolVersion": params.get("protocolVersion", "2025-03-26"),
                "capabilities": {"tools": {"listChanged": False}},
                "serverInfo": {"name": "ai-nexus-registry", "version": "0.2.0"},
            })

        if method == "ping":
            return result({})

        if method == "tools/list":
            return result({
                "tools": [
                    {
                        "name": "search_integrations",
                        "description": "Search the AI NEXUS integration catalog. Read-only.",
                        "inputSchema": {
                            "type": "object",
                            "properties": {
                                "q": {"type": "string", "maxLength": 120},
                                "category": {"type": "string", "maxLength": 80},
                                "status": {"type": "string", "enum": ["listed", "testing", "active", "disabled"]},
                                "limit": {"type": "integer", "minimum": 1, "maximum": 100},
                                "offset": {"type": "integer", "minimum": 0},
                            },
                            "additionalProperties": False,
                        },
                    },
                    {
                        "name": "get_integration",
                        "description": "Retrieve one integration by its registry ID. Read-only.",
                        "inputSchema": {
                            "type": "object",
                            "properties": {"id": {"type": "string", "minLength": 1, "maxLength": 64}},
                            "required": ["id"],
                            "additionalProperties": False,
                        },
                    },
                ]
            })

        if method == "tools/call":
            name = params.get("name")
            arguments = params.get("arguments") or {}
            if not isinstance(arguments, dict):
                return error(-32602, "Tool arguments must be an object.")

            try:
                if name == "search_integrations":
                    allowed = {"q", "category", "status", "limit", "offset"}
                    if set(arguments) - allowed:
                        return error(-32602, "Unsupported search argument.")
                    limit = arguments.get("limit", 20)
                    offset = arguments.get("offset", 0)
                    if not isinstance(limit, int) or isinstance(limit, bool) or not 1 <= limit <= 100:
                        return error(-32602, "limit must be an integer from 1 to 100.")
                    if not isinstance(offset, int) or isinstance(offset, bool) or offset < 0:
                        return error(-32602, "offset must be a non-negative integer.")
                    items = search_integrations(
                        q=arguments.get("q"),
                        category=arguments.get("category"),
                        integration_status=arguments.get("status"),
                        limit=limit,
                        offset=offset,
                    )
                    data = [item.model_dump(mode="json") for item in items]
                elif name == "get_integration":
                    if set(arguments) != {"id"} or not isinstance(arguments.get("id"), str):
                        return error(-32602, "Provide only a string id.")
                    item = get_integration(arguments["id"])
                    data = item.model_dump(mode="json")
                else:
                    return error(-32602, "Unknown tool.")
            except Exception as exc:
                # Never leak stack traces, credentials, or internal exception details.
                if getattr(exc, "status_code", None) == 404:
                    return error(-32004, "Integration not found.")
                return error(-32603, "The registry tool could not complete the request.")

            return result({
                "content": [{"type": "text", "text": json.dumps(data, ensure_ascii=False)}],
                "structuredContent": data,
                "isError": False,
            })

        return error(-32601, "Method not found.")

    return router
