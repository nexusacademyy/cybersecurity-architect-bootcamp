# STAND-IN for Kestrel's Shipment API (fictional). It prints one line for every
# request it receives, so its own log shows exactly what the gateway let through.
import json, sys
from http.server import BaseHTTPRequestHandler, HTTPServer

class H(BaseHTTPRequestHandler):
    def answer(self):
        n = int(self.headers.get("content-length") or 0)
        self.rfile.read(n)
        who = self.headers.get("x-kestrel-subject", "-")[:8]
        org = self.headers.get("x-kestrel-org", "-")
        tok = "yes" if self.headers.get("authorization") else "no"
        print(f"seen {self.command} {self.path} org={org} subject={who} token={tok}", flush=True)
        body = json.dumps({"served_by": "stand-in", "path": self.path, "org": org})
        self.send_response(201 if self.command == "POST" else 200)
        self.send_header("content-type", "application/json")
        self.end_headers()
        self.wfile.write(body.encode() + b"\n")
    do_GET = do_POST = answer
    def log_message(self, *a):
        pass

HTTPServer(("0.0.0.0", 8080), H).serve_forever()
