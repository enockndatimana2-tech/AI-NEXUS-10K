# AI NEXUS 10K

AI NEXUS 10K is a Flutter Android client and FastAPI backend for discovering, cataloguing, and securely integrating AI services.

> **Honest project status:** the repository contains an Android UI, a searchable integration registry, protected registry administration, an audit trail, and a read-only MCP gateway. The 10,000-integration figure is a capacity target, not a claim that 10,000 providers are already verified or connected.

## Repository layout

- `.github/workflows/` — backend tests and Android APK build
- `backend/` — FastAPI API, chat proxy, discovery catalog, registry, MCP gateway and tests
- `mobile/` — Flutter Android client
- `render.yaml` — Render web-service blueprint
- `.env.example` — local environment-variable template

## Backend capabilities

- `GET /health` — health check
- `POST /api/v1/chat` — authenticated OpenAI-compatible AI chat proxy with General, Research, Coding, Writing, Tutor and Kali & Cybersecurity modes; provider key remains server-side
- `GET /api/v1/integrations` and `GET /api/v1/integrations/{id}` — searchable integration registry
- `GET /api/v1/discovery/candidates` — curated discovery catalog
- Admin-token protected registry create/delete, candidate import and audit endpoints
- `POST /mcp` — read-only MCP JSON-RPC gateway

Discovery catalog entries are not live provider connections. Provider-specific adapters and explicit authorization must be implemented before a provider is described as connected.

## Deploy the backend on Render

1. Create a new Blueprint deployment in Render and select this GitHub repository.
2. Render reads `render.yaml` and creates the `ai-nexus-10k-api` Docker web service.
3. Set the `OPENAI_API_KEY` environment variable in the Render service to enable AI chat. Do not put this key in GitHub source code or the Android app.
4. Wait for deployment to finish, then open `https://YOUR-SERVICE.onrender.com/health`. A healthy service returns JSON with `"status":"ok"`.
5. Copy the service's HTTPS base URL (without `/health`); this is the Android API URL.

The free Render service uses `/tmp/nexus.db`, which is ephemeral. Registry data may be lost when the instance restarts or is redeployed. Use a persistent disk or managed database before relying on stored registry records.

## Android APK build

The Android app reads its backend address from the compile-time `API_BASE_URL` value. It no longer assumes an old Railway URL.

For a local build:

```bash
cd mobile
flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=https://YOUR-SERVICE.onrender.com
```

For GitHub Actions builds, add a repository variable named `NEXUS_API_BASE_URL` under **Settings → Secrets and variables → Actions → Variables**. Set its value to the Render HTTPS base URL, for example `https://ai-nexus-10k-api.onrender.com` (use the actual URL shown by Render). The workflow injects this value into the APK. If it is not configured, the APK still builds but the app explains that its backend URL is missing.

After a successful Android workflow, download the `AI-NEXUS-10K-release-apk` artifact from the repository's Actions tab.

## Local backend development

```bash
cd backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
export NEXUS_DB_PATH=./nexus.db
export NEXUS_ADMIN_TOKEN="$(python -c 'import secrets; print(secrets.token_urlsafe(48))')"
uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

Set `OPENAI_API_KEY` in the backend environment to enable chat. `OPENAI_MODEL` selects the provider model and `OPENAI_BASE_URL` selects an OpenAI-compatible endpoint; both are configured on the server, never in the APK. The mobile chat offers six guided modes: General, Research, Coding, Writing, Tutor and Kali & Cybersecurity. Android voice input and spoken replies are available when the device provides compatible speech-recognition and text-to-speech services. Cybersecurity mode provides defensive guidance, authorized assessment planning, Kali tool explanations, Linux/network fundamentals, hardening and incident-response help. It does not execute commands on the phone or connect to a Kali machine; a separately authorized and audited device integration is required for that. Research mode does not imply live web browsing; connect a browsing/search adapter before advertising live research. Interactive API docs are available at `/docs`.

## Local Termux diagnostics bridge

The Android app includes a local diagnostics screen that can connect to a Python bridge running in Termux on the same Android phone. It is not a remote shell and is not exposed through Railway.

1. In Termux, install the optional diagnostic commands with `pkg install procps iproute2 -y`.
2. Create a private token once:
   `python -c "import secrets,pathlib; p=pathlib.Path.home()/'.nexus_bridge_token'; p.write_text(secrets.token_urlsafe(32)); p.chmod(0o600); print('Token created')"`
3. Follow [the Termux bridge setup guide](docs/TERMUX_BRIDGE.md) to create and start the local bridge. Keep Termux running.
4. View the token locally in Termux with `cat ~/.nexus_bridge_token`, then paste it directly into the app. Never send it in chat or commit it to GitHub.
5. The app connects to `http://localhost:8765` and enables only the bridge's fixed read-only diagnostics allowlist.

This bridge exposes Termux diagnostics only. Kali Linux / NetHunter tools require a separate NetHunter installation and are not installed or provisioned by this app. Stopping Termux stops the bridge. The first implementation does not allow arbitrary shell commands.

## Security and production readiness

Before enterprise production, complete and verify user identity/OAuth, role-based access, per-user API keys, rate limiting, PostgreSQL migrations, backups, monitoring, secret rotation, tenant isolation, and provider-specific adapter tests. Never embed provider credentials or the admin token in the APK.


## Legal notices

The Android app includes in-app Copyright, Privacy Policy, and Disclaimer pages under **Profile → Copyright · Privacy · Disclaimer**. The corresponding source documents are in `docs/COPYRIGHT.md`, `docs/PRIVACY_POLICY.md`, and `docs/DISCLAIMER.md`. These notices describe the current implementation and should receive jurisdiction-specific legal review and a monitored publisher contact before public release.


## Multilingual interface

The Android client includes a language selector in **Profile → App language** with English, Kinyarwanda, French and Kiswahili. The current translation coverage includes the primary navigation and account/legal controls; other screens and legal documents may still display English while translations are expanded. Language selection currently applies during the running app session.
