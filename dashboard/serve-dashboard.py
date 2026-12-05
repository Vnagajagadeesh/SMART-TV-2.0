"""Local-only HTTP server for the SMART TV 2.0 dashboard (binds 127.0.0.1 only)."""
import http.server
import os
import socketserver
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PORT = int(os.environ.get("SMARTTV_DASHBOARD_PORT", "8765"))


class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(ROOT), **kwargs)


if __name__ == "__main__":
    with socketserver.TCPServer(("127.0.0.1", PORT), QuietHandler) as httpd:
        print(f"SMART TV 2.0 Dashboard: http://127.0.0.1:{PORT}/dashboard/")
        httpd.serve_forever()
