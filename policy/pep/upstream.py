# STAND-IN for Kestrel's Shipment API (fictional). It answers every request it
# receives, so anything that reaches it was allowed by the PEP.
import json
from http.server import BaseHTTPRequestHandler, HTTPServer

class H(BaseHTTPRequestHandler):
    def answer(self):
        body = json.dumps({"served_by": "stand-in", "method": self.command,
                           "path": self.path, "subject": self.headers.get("x-kestrel-subject", "-")})
        self.send_response(200)
        self.send_header("content-type", "application/json")
        self.end_headers()
        self.wfile.write(body.encode() + b"\n")
    do_GET = do_POST = answer
    def log_message(self, *a):
        pass

HTTPServer(("0.0.0.0", 8080), H).serve_forever()
