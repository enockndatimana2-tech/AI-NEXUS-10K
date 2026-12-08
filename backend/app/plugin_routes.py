"""Per-user plugin catalog, installation and settings API.

Catalog records describe capabilities; they do not imply third-party services are connected.
Provider credentials must be configured through a dedicated OAuth flow or server-side secret store.
"""
import json
import re
import sqlite3
from datetime import datetime, timezone
from uuid import uuid4

from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel, Field

CATALOG_CAPACITY = 10000

PLUGIN_CATALOG = [
    {"id": "nexus_chat", "name": "NEXUS AI Chat", "category": "AI Core", "provider": "AI NEXUS", "description": "Authenticated assistant conversations through the configured AI model.", "capabilities": ["chat", "reasoning"], "adapter_status": "ready", "connection_required": False},
    {"id": "integration_registry", "name": "Integration Registry", "category": "AI Core", "provider": "AI NEXUS", "description": "Search and browse registered AI services and tools.", "capabilities": ["search", "catalog"], "adapter_status": "ready", "connection_required": False},
    {"id": "usage_analytics", "name": "Usage Analytics", "category": "AI Core", "provider": "AI NEXUS", "description": "View account activity and usage totals.", "capabilities": ["analytics"], "adapter_status": "ready", "connection_required": False},
    {"id": "web_search", "name": "Web Search", "category": "Research", "provider": "External provider required", "description": "Search current public web information when a search provider is connected.", "capabilities": ["web_search", "research"], "adapter_status": "catalog_only", "connection_required": True},
    {"id": "image_generation", "name": "Image Generation", "category": "Creative AI", "provider": "Image provider required", "description": "Create images using an authorized image-generation provider.", "capabilities": ["image_generation"], "adapter_status": "catalog_only", "connection_required": True},
    {"id": "file_analysis", "name": "File Analysis", "category": "Productivity", "provider": "AI NEXUS", "description": "Analyze supported documents after secure file-processing is enabled.", "capabilities": ["document_analysis"], "adapter_status": "planned", "connection_required": False},
    {"id": "voice_assistant", "name": "Voice Assistant", "category": "Audio AI", "provider": "Audio provider required", "description": "Speech recognition and speech synthesis with an authorized provider.", "capabilities": ["speech_to_text", "text_to_speech"], "adapter_status": "catalog_only", "connection_required": True},
    {"id": "code_assistant", "name": "Code Assistant", "category": "Developer Tools", "provider": "AI NEXUS", "description": "Code explanation, review and generation through AI chat.", "capabilities": ["code_generation", "code_review"], "adapter_status": "ready", "connection_required": False},
    {"id": "data_analytics", "name": "Data Analytics", "category": "Productivity", "provider": "AI NEXUS", "description": "Structured data analysis workflows.", "capabilities": ["data_analysis", "charts"], "adapter_status": "planned", "connection_required": False},
    {"id": "translation", "name": "Translation", "category": "Language", "provider": "AI NEXUS", "description": "Multilingual translation through AI chat.", "capabilities": ["translation"], "adapter_status": "ready", "connection_required": False},
    {"id": "summarization", "name": "Document Summarizer", "category": "Productivity", "provider": "AI NEXUS", "description": "Summarize text supplied to the assistant.", "capabilities": ["summarization"], "adapter_status": "ready", "connection_required": False},
    {"id": "maps_places", "name": "Maps & Places", "category": "Location", "provider": "Maps provider required", "description": "Place search and geographic lookups through an authorized provider.", "capabilities": ["maps", "places"], "adapter_status": "catalog_only", "connection_required": True},
    {"id": "calendar", "name": "Calendar", "category": "Productivity", "provider": "Calendar provider required", "description": "Calendar events and scheduling after OAuth authorization.", "capabilities": ["calendar", "scheduling"], "adapter_status": "catalog_only", "connection_required": True},
    {"id": "email", "name": "Email", "category": "Productivity", "provider": "Email provider required", "description": "Email search and drafting after OAuth authorization.", "capabilities": ["email"], "adapter_status": "catalog_only", "connection_required": True},
    {"id": "cloud_storage", "name": "Cloud Storage", "category": "Files", "provider": "Storage provider required", "description": "Cloud file access after OAuth authorization.", "capabilities": ["file_storage"], "adapter_status": "catalog_only", "connection_required": True},
    {"id": "github", "name": "GitHub Developer", "category": "Developer Tools", "provider": "GitHub", "description": "Repository, issue and pull-request workflows after connecting GitHub.", "capabilities": ["repositories", "issues", "pull_requests"], "adapter_status": "catalog_only", "connection_required": True},
    {"id": "automation", "name": "Workflow Automation", "category": "Automation", "provider": "Automation provider required", "description": "Trigger approved workflows in connected services.", "capabilities": ["automation", "workflows"], "adapter_status": "planned", "connection_required": True},
    {"id": "database", "name": "Database Connector", "category": "Developer Tools", "provider": "Database provider required", "description": "Query authorized databases through scoped connectors.", "capabilities": ["database_query"], "adapter_status": "planned", "connection_required": True},
    {"id": "security_audit", "name": "Security Audit", "category": "Security", "provider": "AI NEXUS", "description": "Security guidance and configuration review; not a substitute for penetration testing.", "capabilities": ["security_review"], "adapter_status": "planned", "connection_required": False},
    {"id": "browser_agent", "name": "Browser Agent", "category": "Automation", "provider": "Browser runtime required", "description": "Perform approved browser tasks through a separately configured browser runtime.", "capabilities": ["browser_automation"], "adapter_status": "planned", "connection_required": True},
    {"id": "knowledge_base", "name": "Knowledge Base", "category": "Research", "provider": "AI NEXUS", "description": "Search user-authorized knowledge sources after indexing is enabled.", "capabilities": ["knowledge_search", "retrieval"], "adapter_status": "planned", "connection_required": False},
]


class PluginCatalogIn(BaseModel):
    id: str = Field(pattern=r"^[a-z0-9][a-z0-9_-]{1,59}$")
    name: str = Field(min_length=2, max_length=100)
    category: str = Field(min_length=2, max_length=60)
    provider: str = Field(min_length=2, max_length=100)
    description: str = Field(default="", max_length=1200)
    capabilities: list[str] = Field(default_factory=list, max_length=30)
    adapter_status: str = Field(default="planned", pattern="^(ready|catalog_only|planned)$")
    connection_required: bool = True


class PluginSettingsIn(BaseModel):
    enabled: bool | None = None
    settings: dict[str, str | int | float | bool | None] = Field(default_factory=dict, max_length=20)


def create_plugin_router(connect, require_user, require_admin):
    router = APIRouter(prefix="/api/v1/plugins", tags=["plugins"])

    with connect() as db:
        db.execute("""
            CREATE TABLE IF NOT EXISTS user_plugins (
                user_id TEXT NOT NULL,
                plugin_id TEXT NOT NULL,
                enabled INTEGER NOT NULL DEFAULT 1,
                settings_json TEXT NOT NULL DEFAULT '{}',
                installed_at TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                PRIMARY KEY (user_id, plugin_id)
            )
        """)
        db.execute("CREATE INDEX IF NOT EXISTS idx_user_plugins_user ON user_plugins(user_id)")
        db.commit()

    def ensure_plugin_table():
        with connect() as db:
            db.execute("""
                CREATE TABLE IF NOT EXISTS plugin_catalog (
                    id TEXT PRIMARY KEY,
                    name TEXT NOT NULL,
                    category TEXT NOT NULL,
                    provider TEXT NOT NULL,
                    description TEXT NOT NULL,
                    capabilities TEXT NOT NULL,
                    adapter_status TEXT NOT NULL,
                    connection_required INTEGER NOT NULL DEFAULT 1,
                    created_at TEXT NOT NULL
                )
            """)
            db.execute("""
                CREATE TABLE IF NOT EXISTS user_plugins (
                    user_id TEXT NOT NULL,
                    plugin_id TEXT NOT NULL,
                    enabled INTEGER NOT NULL DEFAULT 1,
                    settings_json TEXT NOT NULL DEFAULT '{}',
                    installed_at TEXT NOT NULL,
                    updated_at TEXT NOT NULL,
                    PRIMARY KEY (user_id, plugin_id)
                )
            """)
            db.execute("CREATE INDEX IF NOT EXISTS idx_user_plugins_user ON user_plugins(user_id)")
            now = datetime.now(timezone.utc).isoformat()
            for item in PLUGIN_CATALOG:
                db.execute(
                    "INSERT OR IGNORE INTO plugin_catalog (id,name,category,provider,description,capabilities,adapter_status,connection_required,created_at) VALUES (?,?,?,?,?,?,?,?,?)",
                    (item["id"], item["name"], item["category"], item["provider"], item["description"],
                     json.dumps(item["capabilities"]), item["adapter_status"], int(item["connection_required"]), now),
                )
            db.commit()

    def plugin_by_id(plugin_id):
        ensure_plugin_table()
        with connect() as db:
            row = db.execute("SELECT * FROM plugin_catalog WHERE id=?", (plugin_id,)).fetchone()
        if row is None:
            return None
        item = dict(row)
        item["capabilities"] = json.loads(item["capabilities"])
        item["connection_required"] = bool(item["connection_required"])
        return item

    def safe_settings(settings):
        blocked = {"api_key", "apikey", "token", "secret", "password", "credential", "authorization"}
        for key, value in settings.items():
            normalized = key.lower().replace("-", "_")
            if any(word in normalized for word in blocked):
                raise HTTPException(status_code=422, detail="Secrets cannot be stored in plugin preferences. Use a server-side connection flow.")
            if len(key) > 60 or (isinstance(value, str) and len(value) > 500):
                raise HTTPException(status_code=422, detail="Plugin preference is too large.")
        return settings

    @router.post("/catalog", status_code=status.HTTP_201_CREATED, dependencies=[Depends(require_admin)])
    def add_catalog_plugin(payload: PluginCatalogIn):
        ensure_plugin_table()
        now = datetime.now(timezone.utc).isoformat()
        with connect() as db:
            count = db.execute("SELECT COUNT(*) AS n FROM plugin_catalog").fetchone()["n"]
            if count >= CATALOG_CAPACITY:
                raise HTTPException(status_code=409, detail="Plugin catalog capacity has been reached.")
            try:
                db.execute(
                    "INSERT INTO plugin_catalog (id,name,category,provider,description,capabilities,adapter_status,connection_required,created_at) VALUES (?,?,?,?,?,?,?,?,?)",
                    (payload.id, payload.name, payload.category, payload.provider, payload.description,
                     json.dumps(payload.capabilities), payload.adapter_status, int(payload.connection_required), now),
                )
                db.commit()
            except sqlite3.IntegrityError:
                raise HTTPException(status_code=409, detail="A plugin with this ID already exists.")
        return {"id": payload.id, **payload.model_dump(), "created_at": now}

    @router.get("")
    def list_plugins(
        q: str | None = Query(default=None, max_length=100),
        category: str | None = Query(default=None, max_length=60),
        installed_only: bool = False,
        user=Depends(require_user),
    ):
        ensure_plugin_table()
        with connect() as db:
            rows = db.execute(
                "SELECT plugin_id,enabled,settings_json,installed_at,updated_at FROM user_plugins WHERE user_id=?",
                (user["id"],),
            ).fetchall()
        installed = {row["plugin_id"]: row for row in rows}
        with connect() as db:
            catalog_rows = db.execute("SELECT * FROM plugin_catalog ORDER BY category,name").fetchall()
        items = []
        for catalog_row in catalog_rows:
            plugin = dict(catalog_row)
            plugin["capabilities"] = json.loads(plugin["capabilities"])
            plugin["connection_required"] = bool(plugin["connection_required"])
            if installed_only and plugin["id"] not in installed:
                continue
            if category and plugin["category"].lower() != category.lower():
                continue
            if q and q.lower() not in (plugin["name"] + " " + plugin["description"] + " " + plugin["category"]).lower():
                continue
            row = installed.get(plugin["id"])
            items.append({
                **plugin,
                "installed": row is not None,
                "enabled": bool(row["enabled"]) if row else False,
                "settings": json.loads(row["settings_json"]) if row else {},
                "installed_at": row["installed_at"] if row else None,
                "updated_at": row["updated_at"] if row else None,
                "connection_status": "requires_connection" if plugin["connection_required"] else "not_required",
            })
        return {"items": items, "count": len(items), "catalog_count": len(catalog_rows), "catalog_capacity": CATALOG_CAPACITY}

    @router.post("/{plugin_id}/install", status_code=status.HTTP_201_CREATED)
    def install_plugin(plugin_id: str, user=Depends(require_user)):
        plugin = plugin_by_id(plugin_id)
        if plugin is None:
            raise HTTPException(status_code=404, detail="Plugin not found in the catalog.")
        ensure_plugin_table()
        now = datetime.now(timezone.utc).isoformat()
        with connect() as db:
            db.execute(
                "INSERT OR IGNORE INTO user_plugins (user_id,plugin_id,enabled,settings_json,installed_at,updated_at) VALUES (?,?,1,'{}',?,?)",
                (user["id"], plugin_id, now, now),
            )
            db.commit()
            row = db.execute("SELECT enabled,settings_json,installed_at,updated_at FROM user_plugins WHERE user_id=? AND plugin_id=?", (user["id"], plugin_id)).fetchone()
        return {"plugin_id": plugin_id, "installed": True, "enabled": bool(row["enabled"]), "settings": json.loads(row["settings_json"]), "adapter_status": plugin["adapter_status"], "connection_required": plugin["connection_required"], "installed_at": row["installed_at"]}

    @router.delete("/{plugin_id}/install")
    def uninstall_plugin(plugin_id: str, user=Depends(require_user)):
        ensure_plugin_table()
        with connect() as db:
            db.execute("DELETE FROM user_plugins WHERE user_id=? AND plugin_id=?", (user["id"], plugin_id))
            db.commit()
        return {"plugin_id": plugin_id, "installed": False}

    @router.patch("/{plugin_id}/settings")
    def update_plugin_settings(plugin_id: str, payload: PluginSettingsIn, user=Depends(require_user)):
        plugin = plugin_by_id(plugin_id)
        if plugin is None:
            raise HTTPException(status_code=404, detail="Plugin not found in the catalog.")
        safe_settings(payload.settings)
        ensure_plugin_table()
        now = datetime.now(timezone.utc).isoformat()
        with connect() as db:
            row = db.execute("SELECT enabled,settings_json FROM user_plugins WHERE user_id=? AND plugin_id=?", (user["id"], plugin_id)).fetchone()
            if row is None:
                raise HTTPException(status_code=404, detail="Install this plugin before changing its settings.")
            enabled = int(payload.enabled) if payload.enabled is not None else row["enabled"]
            existing = json.loads(row["settings_json"])
            existing.update(payload.settings)
            db.execute("UPDATE user_plugins SET enabled=?,settings_json=?,updated_at=? WHERE user_id=? AND plugin_id=?",
                       (enabled, json.dumps(existing, separators=(",", ":")), now, user["id"], plugin_id))
            db.commit()
        return {"plugin_id": plugin_id, "installed": True, "enabled": bool(enabled), "settings": existing, "adapter_status": plugin["adapter_status"], "connection_required": plugin["connection_required"]}

    return router
