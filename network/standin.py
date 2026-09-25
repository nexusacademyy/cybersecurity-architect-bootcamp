"""standin.py NAME [BIND] [PORT] - a STAND-IN for one Kestrel service (fictional).
It answers every GET with its own name, plus the caller's workload identity
when a sidecar has passed one on. It does nothing else."""
import http.server, re, sys
name = sys.argv[1]
bind = sys.argv[2] if len(sys.argv) > 2 else "0.0.0.0"
port = int(sys.argv[3]) if len(sys.argv) > 3 else 8080


class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        m = re.search(r"URI=([^;,]+)", self.headers.get("x-forwarded-client-cert", ""))
        body = (f"{name}: ok" + (f", caller {m.group(1)}" if m else "") + "\n").encode()
        self.send_response(200)
        self.send_header("content-type", "text/plain")
        self.send_header("content-length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *a):
        pass


http.server.ThreadingHTTPServer((bind, port), H).serve_forever()
