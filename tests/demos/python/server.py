import json
import os
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = int(os.environ.get("PORT", "8000"))
NAME = os.environ.get("SERVICE_NAME", "Nellyx Service")

PAGE = f"""<!doctype html>
<html lang="es"><head><meta charset="utf-8"><title>{NAME}</title>
<style>
body{{margin:0;min-height:100vh;display:grid;place-content:center;background:#0f0e0d;color:#D8D2C3;font:16px/1.6 ui-sans-serif,system-ui,sans-serif;text-align:center}}
h1{{margin:0 0 .5rem;font-size:2rem}} strong{{color:#d14124}} code{{font-family:ui-monospace,monospace}}
</style></head>
<body><h1>{NAME}</h1>
<p>Python <strong>{sys.version.split()[0]}</strong> · puerto <strong>{PORT}</strong></p>
<p>Demo de <code>tests/demos/python</code>. <a href="/health" style="color:#d14124">/health</a></p>
</body></html>"""


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path in ("/health", "/healthz"):
            body = json.dumps(
                {
                    "status": "ok",
                    "runtime": "python",
                    "version": sys.version.split()[0],
                    "service": NAME,
                    "port": PORT,
                }
            )
            self.reply(200, "application/json", body)
            return

        self.reply(200, "text/html; charset=utf-8", PAGE)

    def reply(self, status, content_type, body):
        data = body.encode()
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    print(f"demo python escuchando en :{PORT}")
    HTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
