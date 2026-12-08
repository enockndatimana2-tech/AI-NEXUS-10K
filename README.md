# AI NEXUS 10K

AI NEXUS 10K is a Flutter Android client and FastAPI backend for discovering, cataloguing, and securely integrating AI services.

> **Honest project status:** the repository contains an Android UI, a searchable integration registry, protected registry administration, an audit trail, and a read-only MCP gateway. The 10,000-integration figure is a capacity target, not a claim that 10,000 providers are already verified or connected.

## Repository layout

```text
.
├── .github/workflows/
│   ├── backend-ci.yml
│   └── mobile-apk.yml
├── backend/
│   ├── app/main.py
│   ├── app/mcp_gateway.py
│   ├── tests/
│   ├── Dockerfile
│   └── requirements.txt
├── mobile/
│   ├── lib/main.dart
│   ├── test/
│   └── pubspec.yaml
├── docker-compose.yml
└── .env.example
```

## Backend capabilities

- FastAPI health endpoint: `GET /health`
- AI chat proxy: `POST /api/v1/chat` (OpenAI-compatible; API key stays server-side)
- Integration registry: `GET /api/v1/integrations`
- Search, category/status filters, and pagination
- Integration lookup: `GET /api/v1/integrations/{id}`
- Curated discovery catalog: `GET /api/v1/discovery/candidates`
- Candidate search by text/category, with verification state and capability metadata
- Admin-protected candidate import: `POST /api/v1/discovery/import/{candidate_id}`
- Discovery imports are created as `listed`; no provider is automatically activated or called
- Admin-token protected create/delete operations
- Admin audit log: `GET /api/v1/admin/audit`
- MCP JSON-RPC endpoint: `POST /mcp`
- MCP tools: `search_integrations` and `get_integration`
- SQLite persistence for the initial single-node deployment
- Docker Compose deployment bound to localhost

The MCP gateway exposes registry discovery only. It does not execute arbitrary URLs, run shell commands, or connect to provider accounts. Provider-specific adapters and explicit user authorization must be implemented and tested before live integrations are enabled.

## Backend setup on Ubuntu 24.04

Install Docker Engine and the Docker Compose plugin, then from the repository root:

```bash
cp .env.example .env
python3 -c 'import secrets; print(secrets.token_urlsafe(48))'
```

Put the generated value in `.env` as `NEXUS_ADMIN_TOKEN`. Never commit `.env` or place this token in the Android app.

Start the API:

```bash
docker compose up -d --build
docker compose ps
curl http://127.0.0.1:8000/health
```

The API is intentionally bound to loopback. Configure a TLS reverse proxy and firewall before remote access. Back up the Docker volume `nexus_data`.

Set `OPENAI_API_KEY` in the backend environment to enable AI chat. Optionally set `OPENAI_MODEL` (default `gpt-4o-mini`) and `OPENAI_BASE_URL` (default `https://api.openai.com/v1`). Keep the key only in the server environment; never add it to Flutter or GitHub source files.

Interactive API documentation is available at `http://127.0.0.1:8000/docs` on the VPS.

## Android APK build

The mobile project is under `mobile/`. GitHub Actions runs Flutter analysis and tests, then builds a release APK. Open the repository's Actions tab and download the `AI-NEXUS-10K-release-apk` artifact after a successful run.

The Android client now connects its chat screen to the secure backend chat proxy and loads registry/discovery data. AI chat requires `OPENAI_API_KEY` configured on the backend service. Account authentication, voice recognition, persistent production database storage, and provider-specific account connections remain future work.

## MCP client example

Configure an MCP client to connect to the deployed HTTPS endpoint ending in `/mcp`. The gateway currently provides:
- `initialize`
- `ping`
- `tools/list`
- `tools/call` for `search_integrations` and `get_integration`

Use a TLS-protected URL. Do not expose the local admin token to MCP clients.

## Security and production readiness

Before enterprise production, complete and independently verify:
- user identity, OAuth, role-based access, and per-user API keys
- provider-specific adapters, credential vaulting, consent, and revocation
- PostgreSQL migrations and tested backup/restore
- rate limiting, abuse controls, and tenant isolation
- monitoring, alerting, retention policies, and incident response
- integration-source ingestion, deduplication, provenance, and verification
- Android-to-API integration and signed release management

Do not mark a provider as active until its connection and permissions have been tested. Never store provider secrets in public registry records or in the APK.

## Development checks

Backend CI runs pytest on Python 3.12. Mobile CI runs Flutter analysis, tests, and an APK build. A green workflow validates those checks only; it does not certify external provider integrations or a live production deployment.
