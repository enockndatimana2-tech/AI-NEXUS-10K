import os
import sqlite3
from contextlib import asynccontextmanager
from datetime import datetime, timezone
from pathlib import Path
from typing import Literal
from uuid import uuid4

from fastapi import Depends, FastAPI, Header, HTTPException, Query, status
from pydantic import BaseModel, Field, HttpUrl

DB_PATH = Path(os.getenv("NEXUS_DB_PATH", "/data/nexus.db"))
ADMIN_TOKEN = os.getenv("NEXUS_ADMIN_TOKEN", "")


def connect():
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn


def init_db():
    with connect() as db:
        db.execute("""
            CREATE TABLE IF NOT EXISTS integrations (
                id TEXT PRIMARY KEY,
                name TEXT NOT NULL,
                description TEXT NOT NULL,
                category TEXT NOT NULL,
                provider TEXT NOT NULL,
                endpoint TEXT,
                docs_url TEXT,
                status TEXT NOT NULL DEFAULT 'listed',
                capabilities TEXT NOT NULL DEFAULT '',
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL
            )
        """)
        db.execute("CREATE INDEX IF NOT EXISTS idx_integrations_category ON integrations(category)")
        db.execute("CREATE INDEX IF NOT EXISTS idx_integrations_status ON integrations(status)")
        db.execute("""
            CREATE TABLE IF NOT EXISTS audit_events (
                id TEXT PRIMARY KEY,
                action TEXT NOT NULL,
                resource_id TEXT NOT NULL,
                actor TEXT NOT NULL DEFAULT 'admin-token',
                created_at TEXT NOT NULL
            )
        """)
        db.execute("CREATE INDEX IF NOT EXISTS idx_audit_created_at ON audit_events(created_at)")
        db.execute("""
            CREATE TABLE IF NOT EXISTS users (
                id TEXT PRIMARY KEY,
                email TEXT NOT NULL UNIQUE COLLATE NOCASE,
                password_hash TEXT NOT NULL,
                password_salt TEXT NOT NULL,
                created_at TEXT NOT NULL
            )
        """)
        db.execute("""
            CREATE TABLE IF NOT EXISTS usage_events (
                id TEXT PRIMARY KEY,
                user_id TEXT,
                event_type TEXT NOT NULL,
                metadata TEXT NOT NULL DEFAULT '{}',
                created_at TEXT NOT NULL,
                FOREIGN KEY(user_id) REFERENCES users(id)
            )
        """)
        db.execute("CREATE INDEX IF NOT EXISTS idx_usage_created_at ON usage_events(created_at)")
        db.commit()


@asynccontextmanager
async def lifespan(app: FastAPI):
    init_db()
    yield


app = FastAPI(
    title="AI NEXUS 10K API",
    version="0.1.0",
    description="Secure foundation for the AI NEXUS integration discovery and registry platform.",
    lifespan=lifespan,
)


class IntegrationIn(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    description: str = Field(default="", max_length=2000)
    category: str = Field(min_length=2, max_length=80)
    provider: str = Field(min_length=2, max_length=120)
    endpoint: HttpUrl | None = None
    docs_url: HttpUrl | None = None
    status: Literal["listed", "testing", "active", "disabled"] = "listed"
    capabilities: list[str] = Field(default_factory=list, max_length=30)


class IntegrationOut(BaseModel):
    id: str
    name: str
    description: str
    category: str
    provider: str
    endpoint: str | None
    docs_url: str | None
    status: str
    capabilities: list[str]
    created_at: str
    updated_at: str


def require_admin(x_admin_token: str | None = Header(default=None)):
    if not ADMIN_TOKEN:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Registry writes are disabled: configure NEXUS_ADMIN_TOKEN.",
        )
    if x_admin_token is None or x_admin_token != ADMIN_TOKEN:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid admin token.")


def serialize(row: sqlite3.Row) -> IntegrationOut:
    item = dict(row)
    item["capabilities"] = [v for v in item["capabilities"].split(",") if v]
    return IntegrationOut(**item)


@app.get("/")
def root():
    return {"service": "AI NEXUS 10K API", "status": "online", "docs": "/docs", "health": "/health"}


@app.get("/health")
def health():
    return {"status": "ok", "service": "ai-nexus-api", "version": app.version}


@app.get("/health/ready")
def readiness():
    """Check that the API can reach its configured SQLite database."""
    try:
        with connect() as db:
            db.execute("SELECT 1").fetchone()
    except sqlite3.Error:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Database is unavailable.",
        )
    return {"status": "ready", "service": "ai-nexus-api", "database": "reachable"}


@app.get("/api/v1/integrations", response_model=list[IntegrationOut])
def list_integrations(
    q: str | None = Query(default=None, max_length=120),
    category: str | None = Query(default=None, max_length=80),
    integration_status: str | None = Query(default=None, alias="status", max_length=20),
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
):
    clauses, params = [], []
    if q:
        clauses.append("(name LIKE ? OR description LIKE ? OR provider LIKE ?)")
        term = f"%{q}%"
        params.extend([term, term, term])
    if category:
        clauses.append("category = ?")
        params.append(category)
    if integration_status:
        clauses.append("status = ?")
        params.append(integration_status)
    where = (" WHERE " + " AND ".join(clauses)) if clauses else ""
    with connect() as db:
        rows = db.execute(
            f"SELECT * FROM integrations{where} ORDER BY name LIMIT ? OFFSET ?",
            [*params, limit, offset],
        ).fetchall()
    return [serialize(row) for row in rows]


@app.get("/api/v1/integrations/{integration_id}", response_model=IntegrationOut)
def get_integration(integration_id: str):
    with connect() as db:
        row = db.execute("SELECT * FROM integrations WHERE id = ?", (integration_id,)).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Integration not found.")
    return serialize(row)


@app.post(
    "/api/v1/integrations",
    response_model=IntegrationOut,
    status_code=status.HTTP_201_CREATED,
    dependencies=[Depends(require_admin)],
)
def create_integration(payload: IntegrationIn):
    now = datetime.now(timezone.utc).isoformat()
    integration_id = str(uuid4())
    values = payload.model_dump()
    values["endpoint"] = str(values["endpoint"]) if values["endpoint"] else None
    values["docs_url"] = str(values["docs_url"]) if values["docs_url"] else None
    with connect() as db:
        db.execute(
            """INSERT INTO integrations
            (id,name,description,category,provider,endpoint,docs_url,status,capabilities,created_at,updated_at)
            VALUES (?,?,?,?,?,?,?,?,?,?,?)""",
            (
                integration_id, values["name"], values["description"], values["category"],
                values["provider"], values["endpoint"], values["docs_url"], values["status"],
                ",".join(values["capabilities"]), now, now,
            ),
        )
        db.execute(
            "INSERT INTO audit_events (id, action, resource_id, created_at) VALUES (?, ?, ?, ?)",
            (str(uuid4()), "integration.created", integration_id, now),
        )
        db.commit()
        row = db.execute("SELECT * FROM integrations WHERE id = ?", (integration_id,)).fetchone()
    return serialize(row)


@app.delete(
    "/api/v1/integrations/{integration_id}",
    status_code=status.HTTP_204_NO_CONTENT,
    dependencies=[Depends(require_admin)],
)
def delete_integration(integration_id: str):
    with connect() as db:
        cursor = db.execute("DELETE FROM integrations WHERE id = ?", (integration_id,))
        if cursor.rowcount:
            db.execute(
                "INSERT INTO audit_events (id, action, resource_id, created_at) VALUES (?, ?, ?, ?)",
                (str(uuid4()), "integration.deleted", integration_id, datetime.now(timezone.utc).isoformat()),
            )
        db.commit()
    if cursor.rowcount == 0:
        raise HTTPException(status_code=404, detail="Integration not found.")
    return None



@app.get("/api/v1/admin/audit", dependencies=[Depends(require_admin)])
def list_audit_events(limit: int = Query(default=50, ge=1, le=200), offset: int = Query(default=0, ge=0)):
    """Return recent registry write events; secrets and request bodies are never logged."""
    with connect() as db:
        rows = db.execute(
            "SELECT id, action, resource_id, actor, created_at FROM audit_events "
            "ORDER BY created_at DESC LIMIT ? OFFSET ?",
            (limit, offset),
        ).fetchall()
    return [dict(row) for row in rows]


from .mcp_gateway import create_mcp_router

app.include_router(create_mcp_router(list_integrations, get_integration))


from .discovery_routes import create_discovery_router

app.include_router(create_discovery_router(IntegrationIn, create_integration, require_admin))

from .auth_routes import create_auth_router
auth_router, require_user = create_auth_router(connect, require_admin)
app.include_router(auth_router)

from .chat_routes import create_chat_router
app.include_router(create_chat_router(require_user))


from .plugin_routes import create_plugin_router

app.include_router(create_plugin_router(connect, require_user, require_admin))
