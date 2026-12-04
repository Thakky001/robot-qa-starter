"""Local teaching application. Memory-only data; binds to loopback, not production."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import json
import secrets
import threading

ROOT = Path(__file__).resolve().parent
TOKENS = set()
TICKETS = []
LOCK = threading.Lock()


class Handler(BaseHTTPRequestHandler):
    def send_json(self, status, payload):
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def authenticated(self):
        token = self.headers.get("Authorization", "").removeprefix("Bearer ")
        with LOCK:
            return token in TOKENS

    def do_GET(self):
        path = self.path.split("?", 1)[0]
        if path in ("/", "/index.html"):
            body = (ROOT / "index.html").read_bytes()
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
        elif path == "/api/health":
            self.send_json(200, {"status": "ok"})
        elif path == "/api/tickets":
            if not self.authenticated():
                return self.send_json(401, {"error": "Unauthorized"})
            with LOCK:
                data = list(TICKETS)
            self.send_json(200, data)
        else:
            self.send_json(404, {"error": "Not found"})

    def do_POST(self):
        try:
            size = int(self.headers.get("Content-Length", "0"))
            if size > 16384:
                return self.send_json(413, {"error": "Payload too large"})
            payload = json.loads(self.rfile.read(size) or b"{}")
            if not isinstance(payload, dict):
                raise ValueError("Object required")
        except (ValueError, UnicodeDecodeError):
            return self.send_json(400, {"error": "Invalid JSON"})
        if self.path == "/api/login":
            if payload.get("email") == "qa@example.test" and payload.get("password") == "RobotQA123!":
                token = secrets.token_urlsafe(24)
                with LOCK:
                    TOKENS.add(token)
                return self.send_json(200, {"token": token, "name": "QA"})
            return self.send_json(401, {"error": "Invalid email or password"})
        if self.path in ("/api/tickets", "/api/logout"):
            if not self.authenticated():
                return self.send_json(401, {"error": "Unauthorized"})
            if self.path == "/api/logout":
                token = self.headers.get("Authorization", "").removeprefix("Bearer ")
                with LOCK:
                    TOKENS.discard(token)
                return self.send_json(200, {"status": "logged out"})
            title = payload.get("title", "")
            if not isinstance(title, str) or not title.strip():
                return self.send_json(400, {"error": "Title is required"})
            title = title.strip()
            if len(title) > 80:
                return self.send_json(400, {"error": "Title must be 80 characters or fewer"})
            with LOCK:
                ticket = {"id": len(TICKETS) + 1, "title": title, "status": "open"}
                TICKETS.append(ticket)
            return self.send_json(201, ticket)
        self.send_json(404, {"error": "Not found"})


if __name__ == "__main__":
    print("QA Lab: http://127.0.0.1:8271 (Ctrl+C to stop; data resets on restart)", flush=True)
    try:
        ThreadingHTTPServer(("127.0.0.1", 8271), Handler).serve_forever()
    except KeyboardInterrupt:
        print("\nQA Lab stopped")
