# AI NEXUS API — Discovery & Registry v0.1

This is the first backend foundation. It provides a searchable integration registry and protected write operations. It does not claim to discover or connect 10,000 live services yet.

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
- `DELETE /api/v1/integrations/{id}` — delete a record; requires `X-Admin-Token`.

Registry writes fail closed when `NEXUS_ADMIN_TOKEN` is missing. Keep that token on trusted server-side clients only; never embed it in the Android APK.

## Docker

At repository root, copy `.env.example` to `.env`, replace the token with a long random secret, then run:

```bash
docker compose up -d --build
docker compose logs -f api
```

The service binds to localhost port 8000. Put a TLS reverse proxy (for example Caddy or Nginx) in front before exposing it publicly. Back up the named `nexus_data` volume.

## Production hardening still required

Before public enterprise use, add user identity/OAuth, role-based authorization, per-user API keys, rate limiting, audit events, database migrations, PostgreSQL, secret rotation, monitoring, backups, and provider-specific adapter tests. Do not store provider secrets in registry records.
