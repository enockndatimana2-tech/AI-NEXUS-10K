# AI NEXUS API — Discovery, Registry & MCP Gateway v0.2

AI NEXUS provides a searchable integration catalog, protected registry writes, email/password accounts with signed bearer sessions, per-user usage analytics, a plugin catalogue with per-user install preferences, a metadata-only audit trail, and a read-only Model Context Protocol (MCP) gateway. The 10K target is a catalog capacity goal; records must be sourced and verified before being described as live integrations.

## Run locally

```bash
cd backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
export NEXUS_DB_PATH=./nexus.db
export NEXUS_ADMIN_TOKEN="$(python -c 'import secrets; print(secrets.token_urlsafe(48))')"
uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

Open `/docs` for interactive API documentation and `/health` for the health check.

## API

- `GET /api/v1/integrations` — list, search with `q`, filter by `category` and `status`, paginate with `limit` and `offset`.
- `GET /api/v1/integrations/{id}` — retrieve one record.
- `POST /api/v1/integrations` — create a record; requires `X-Admin-Token`.
- `DELETE /api/v1/integrations/{id}` — delete a record; requires `X-Admin-Token`.\n- `GET /api/v1/admin/audit` — recent registry changes; requires `X-Admin-Token`.\n- `POST /mcp` — MCP JSON-RPC endpoint with `initialize`, `ping`, `tools/list`, and read-only `tools/call`. Exposes `search_integrations` and `get_integration`.
- `POST /api/v1/auth/register` and `/api/v1/auth/login` — email/password registration and sign-in; passwords are PBKDF2-HMAC-SHA256 hashed and sessions are signed bearer tokens.
- `GET /api/v1/auth/me` and `/api/v1/auth/usage` — current account and per-user activity summary.
- `GET /api/v1/plugins` and plugin install/settings routes — catalogue browsing and per-user install preferences; catalogue installation does not create a live provider connection.
- `GET /api/v1/admin/analytics` — admin-token protected account and usage aggregates.

Registry writes fail closed when `NEXUS_ADMIN_TOKEN` is missing. Keep that token on trusted server-side clients only; never embed it in the Android APK.

## Docker

At repository root, copy `.env.example` to `.env`, replace the token with a long random secret, then run:

```bash
docker compose up -d --build
docker compose logs -f api
```

The service binds to localhost port 8000. Put a TLS reverse proxy (for example Caddy or Nginx) in front before exposing it publicly. Back up the named `nexus_data` volume.

## Production hardening still required

The current account foundation does not yet include email verification, password reset, OAuth, refresh-token rotation, role-based user administration, or login/chat rate limiting. Registry audit events cover registry writes; extend audit coverage to security-sensitive account and plugin actions. Add database migrations and a managed PostgreSQL deployment before relying on the service for larger multi-user workloads. Configure automated backups, restore tests, secret rotation, monitoring and alerting. Implement and test provider-specific OAuth/API adapters before describing any catalogue item as connected. Do not store provider secrets in registry records or the Android APK.
