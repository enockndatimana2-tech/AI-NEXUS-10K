# Local Termux bridge setup

This guide connects the AI NEXUS Android app to a restricted diagnostics server running inside Termux on the same Android phone.

## What this does and does not do

- The bridge listens only on `127.0.0.1:8765`; it is not published to the internet and is not routed through Railway.
- Requests to run diagnostics require the private bearer token stored in `~/.nexus_bridge_token`.
- Only the named read-only diagnostics in the allowlist are accepted. Arbitrary shell text is never passed to a shell.
- This is a Termux integration. It does not install Kali NetHunter. NetHunter must be installed separately before Kali-specific tools are available.
- Keep Termux running while using the bridge. Android battery management may stop it in the background.

## 1. Prepare Termux

Run:

```sh
pkg update -y
pkg install python procps iproute2 -y
```

## 2. Create the token

Run once:

```sh
python -c "import secrets,pathlib; p=pathlib.Path.home()/'.nexus_bridge_token'; p.write_text(secrets.token_urlsafe(32)); p.chmod(0o600); print('AI NEXUS token created')"
```

To display the token locally so you can paste it into the app, run:

```sh
cat ~/.nexus_bridge_token
```

Do not send the token to anyone, paste it into chat, or commit it to GitHub.

## 3. Create the bridge script

Create `~/nexus_bridge.py` with the following contents:

```python
from http.server import HTTPServer, BaseHTTPRequestHandler
from pathlib import Path
import json, subprocess, hmac

TOKEN = (Path.home() / ".nexus_bridge_token").read_text().strip()
COMMANDS = {
    "whoami": ["whoami"],
    "pwd": ["pwd"],
    "id": ["id"],
    "uname": ["uname", "-a"],
    "disk": ["df", "-h"],
    "memory": ["free", "-h"],
    "ip": ["ip", "addr"],
    "routes": ["ip", "route"],
}

class Handler(BaseHTTPRequestHandler):
    def send_json(self, status, data):
        body = json.dumps(data).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/health":
            return self.send_json(200, {"status": "ok", "service": "AI NEXUS local bridge"})
        self.send_json(404, {"error": "Not found"})

    def do_POST(self):
        if self.path != "/run":
            return self.send_json(404, {"error": "Not found"})
        auth = self.headers.get("Authorization", "")
        supplied = auth.removeprefix("Bearer ").strip()
        if not hmac.compare_digest(supplied, TOKEN):
            return self.send_json(401, {"error": "Unauthorized"})
        try:
            size = int(self.headers.get("Content-Length", "0"))
            if size < 1 or size > 2048:
                return self.send_json(413, {"error": "Invalid request size"})
            data = json.loads(self.rfile.read(size))
            args = COMMANDS.get(data.get("command"))
            if not args:
                return self.send_json(400, {"error": "Command not allowed"})
            result = subprocess.run(args, capture_output=True, text=True, timeout=8)
            return self.send_json(200, {
                "command": data.get("command"),
                "output": result.stdout[:6000],
                "error": result.stderr[:2000],
                "exit_code": result.returncode,
            })
        except Exception:
            return self.send_json(500, {"error": "Diagnostic command failed"})

    def log_message(self, *args):
        pass

print("AI NEXUS bridge listening on 127.0.0.1:8765")
HTTPServer(("127.0.0.1", 8765), Handler).serve_forever()
```

Then run:

```sh
python -m py_compile ~/nexus_bridge.py
python ~/nexus_bridge.py
```

Keep that Termux session open. The health endpoint is:

`http://127.0.0.1:8765/health`

It should return:

```json
{"status":"ok","service":"AI NEXUS local bridge"}
```

## 4. Connect the Android app

1. Open AI NEXUS → Tools → Kali / Termux Terminal.
2. In Termux, run `cat ~/.nexus_bridge_token`.
3. Copy the token locally and paste it into the app's private-token field.
4. Tap **Save token & connect**. The app stores the token using Android secure storage.
5. Test **Current user**, **Working directory**, and **System information**.

If you stop Termux, restart the script before using the app again.
