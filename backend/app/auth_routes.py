"""Email/password authentication and lightweight first-party usage analytics."""
import base64
import hashlib
import hmac
import json
import re
import secrets
import sqlite3
import time
from datetime import datetime, timezone, timedelta
from uuid import uuid4

from fastapi import APIRouter, Depends, Header, HTTPException, Query, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel, Field

bearer = HTTPBearer(auto_error=False)


def create_auth_router(connect, require_admin):
    router = APIRouter(prefix="/api/v1", tags=["accounts"])
    secret = __import__("os").getenv("NEXUS_AUTH_SECRET", __import__("os").getenv("NEXUS_ADMIN_TOKEN", ""))

    def password_hash(password, salt):
        return hashlib.pbkdf2_hmac("sha256", password.encode(), bytes.fromhex(salt), 310000).hex()

    def b64(value):
        return base64.urlsafe_b64encode(value).rstrip(b"=").decode("ascii")

    def issue_token(user_id):
        if not secret:
            raise HTTPException(status_code=503, detail="Authentication is not configured.")
        now = int(time.time())
        header = b64(json.dumps({"alg": "HS256", "typ": "JWT"}, separators=(",", ":")).encode())
        payload = b64(json.dumps({"sub": user_id, "iat": now, "exp": now + 604800}, separators=(",", ":")).encode())
        signed = (header + "." + payload).encode()
        signature = b64(hmac.new(secret.encode(), signed, hashlib.sha256).digest())
        return header + "." + payload + "." + signature

    def current_user(credentials: HTTPAuthorizationCredentials | None = Depends(bearer)):
        if credentials is None or credentials.scheme.lower() != "bearer":
            raise HTTPException(status_code=401, detail="Sign in to continue.")
        try:
            header, payload, signature = credentials.credentials.split(".")
            signed = (header + "." + payload).encode()
            expected = b64(hmac.new(secret.encode(), signed, hashlib.sha256).digest())
            if not secret or not hmac.compare_digest(signature, expected):
                raise ValueError("signature")
            claims = json.loads(base64.urlsafe_b64decode(payload + "=" * (-len(payload) % 4)))
            if int(claims["exp"]) <= int(time.time()):
                raise ValueError("expired")
            user_id = str(claims["sub"])
        except (ValueError, KeyError, TypeError, json.JSONDecodeError):
            raise HTTPException(status_code=401, detail="Invalid or expired session. Please sign in again.")
        with connect() as db:
            row = db.execute("SELECT id,email,created_at FROM users WHERE id=?", (user_id,)).fetchone()
        if row is None:
            raise HTTPException(status_code=401, detail="Account no longer exists.")
        return dict(row)

    class Credentials(BaseModel):
        email: str = Field(min_length=5, max_length=254)
        password: str = Field(min_length=8, max_length=128)

    def validate_email(email):
        value = email.strip().lower()
        if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", value):
            raise HTTPException(status_code=422, detail="Enter a valid email address.")
        return value

    def token_response(user):
        return {
            "access_token": issue_token(user["id"]),
            "token_type": "bearer",
            "user": {"id": user["id"], "email": user["email"], "created_at": user["created_at"]},
        }

    @router.post("/auth/register", status_code=status.HTTP_201_CREATED)
    def register(payload: Credentials):
        if not secret:
            raise HTTPException(status_code=503, detail="Authentication is not configured.")
        email = validate_email(payload.email)
        user_id = str(uuid4())
        salt = secrets.token_hex(16)
        digest = password_hash(payload.password, salt)
        now = datetime.now(timezone.utc).isoformat()
        try:
            with connect() as db:
                db.execute("INSERT INTO users (id,email,password_hash,password_salt,created_at) VALUES (?,?,?,?,?)",
                           (user_id, email, digest, salt, now))
                db.execute("INSERT INTO usage_events (id,user_id,event_type,created_at) VALUES (?,?,?,?)",
                           (str(uuid4()), user_id, "account.registered", now))
                db.commit()
        except sqlite3.IntegrityError:
            raise HTTPException(status_code=409, detail="An account with this email already exists.")
        return token_response({"id": user_id, "email": email, "created_at": now})

    @router.post("/auth/login")
    def login(payload: Credentials):
        email = validate_email(payload.email)
        with connect() as db:
            row = db.execute("SELECT id,email,password_hash,password_salt,created_at FROM users WHERE email=?",
                             (email,)).fetchone()
        if row is None or not hmac.compare_digest(password_hash(payload.password, row["password_salt"]), row["password_hash"]):
            raise HTTPException(status_code=401, detail="Email or password is incorrect.")
        with connect() as db:
            db.execute("INSERT INTO usage_events (id,user_id,event_type,created_at) VALUES (?,?,?,?)",
                       (str(uuid4()), row["id"], "account.login", datetime.now(timezone.utc).isoformat()))
            db.commit()
        return token_response(dict(row))

    @router.get("/auth/me")
    def me(user=Depends(current_user)):
        return user

    @router.post("/events", status_code=status.HTTP_202_ACCEPTED)
    def record_event(event_type: str = Query(min_length=2, max_length=60), user=Depends(current_user)):
        allowed = {"chat.sent", "integration.search", "discovery.viewed", "dashboard.opened"}
        if event_type not in allowed:
            raise HTTPException(status_code=422, detail="Unsupported event type.")
        with connect() as db:
            db.execute("INSERT INTO usage_events (id,user_id,event_type,created_at) VALUES (?,?,?,?)",
                       (str(uuid4()), user["id"], event_type, datetime.now(timezone.utc).isoformat()))
            db.commit()
        return {"accepted": True}

    @router.get("/auth/usage")
    def my_usage(user=Depends(current_user)):
        with connect() as db:
            total = db.execute("SELECT COUNT(*) AS n FROM usage_events WHERE user_id=?", (user["id"],)).fetchone()["n"]
            recent = db.execute("SELECT event_type,COUNT(*) AS count FROM usage_events WHERE user_id=? AND created_at>=? GROUP BY event_type ORDER BY count DESC",
                                (user["id"], (datetime.now(timezone.utc) - timedelta(days=7)).isoformat())).fetchall()
        return {"total_events": total, "last_7_days": [dict(row) for row in recent]}

    @router.get("/admin/analytics", dependencies=[Depends(require_admin)])
    def analytics():
        since = (datetime.now(timezone.utc) - timedelta(days=7)).isoformat()
        with connect() as db:
            users = db.execute("SELECT COUNT(*) AS n FROM users").fetchone()["n"]
            events = db.execute("SELECT COUNT(*) AS n FROM usage_events").fetchone()["n"]
            recent = db.execute("SELECT event_type,COUNT(*) AS count FROM usage_events WHERE created_at>=? GROUP BY event_type ORDER BY count DESC", (since,)).fetchall()
        return {"users": users, "events": events, "last_7_days": [dict(row) for row in recent]}

    return router, current_user
