"""Bounded health check used by CI; no fixed startup sleep."""
import time
import urllib.error
import urllib.request

for attempt in range(30):
    try:
        with urllib.request.urlopen("http://127.0.0.1:8271/api/health", timeout=1) as r:
            if r.status == 200:
                print("QA Lab is ready")
                break
    except (urllib.error.URLError, TimeoutError):
        time.sleep(0.5)
else:
    raise SystemExit("QA Lab did not become ready within the startup deadline")
