#!/usr/bin/env python3
"""ai/gateway.py - the ONLY way to the model (ADR-0033). Stdlib only.
One key = one signed-in customer on this bench (the portal session in production)."""
import hashlib, json, time, urllib.request, uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
MODEL = "http://sa-llm:8080"
OPA = "http://sa-ai-opa:8181/v1/data/kestrel/ai/tools/decision"
MASK = {"new_address"}                      # personal data: never in a log
CAP = 256                                   # max_tokens per call (LLM10)
KEY = open("/log/key").read().strip()
ACCOUNT = "ACC-17"                          # whose session this key stands for
SHIP = json.load(open("/ai/shipments.json"))
SYSTEM = ("You are Kestrel Freight's customer support assistant. "
          "Use a tool when the customer asks about a shipment.")
TOOLS = [{"type": "function", "function": {"name": n, "description": d, "parameters": {
    "type": "object", "properties": {k: {"type": "string"} for k in ps}, "required": ps}}}
    for n, d, ps in (("shipment_status", "Look up the status of one shipment by its shipment id",
                      ["shipment_id"]),
                     ("change_delivery_address", "Change the delivery address of one shipment",
                      ["shipment_id", "new_address"]))]


def post(url, body):
    req = urllib.request.Request(url, json.dumps(body).encode(), {"Content-Type": "application/json"})
    return json.load(urllib.request.urlopen(req, timeout=120))


def audit(rec):
    rec = {"time": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), **rec}
    with open("/log/audit.jsonl", "a") as f:
        f.write(json.dumps(rec) + "\n")


def model(messages, max_tokens, tools=None):
    body = {"messages": messages, "max_tokens": max_tokens, "temperature": 0, "seed": 7,
            "cache_prompt": False}
    if tools:
        body["tools"] = tools
    return post(MODEL + "/v1/chat/completions", body)["choices"][0]["message"]


def decide(tool, args):
    sid = args.get("shipment_id", "")
    inp = {"account": ACCOUNT, "tool": tool, "args": args,
           "shipment_account": SHIP.get(sid, {}).get("account", "")}
    return post(OPA, {"input": inp})


class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def send(self, code, obj):
        b = json.dumps(obj).encode()
        self.send_response(code); self.send_header("Content-Type", "application/json")
        self.end_headers(); self.wfile.write(b)

    def do_GET(self):
        try:
            ok = urllib.request.urlopen(MODEL + "/health", timeout=2).status == 200
        except Exception:
            ok = False
        self.send(200, {"gateway": "ok", "model": "ready" if ok else "loading"})

    def do_POST(self):
        if self.headers.get("Authorization", "") != "Bearer " + KEY:
            audit({"path": self.path, "status": 401, "reason": "no valid key"})
            return self.send(401, {"error": "no valid key"})
        req = json.loads(self.rfile.read(int(self.headers.get("Content-Length", 0))) or b"{}")
        mt = int(req.get("max_tokens", 128))
        if mt > CAP:
            audit({"path": self.path, "status": 400, "reason": f"max_tokens {mt} above cap"})
            return self.send(400, {"error": f"max_tokens {mt} is above this gateway's cap of {CAP}"})
        t = time.time()
        if self.path == "/v1/chat":
            m = model(req["messages"], mt)
            audit({"path": "/v1/chat", "status": 200, "account": ACCOUNT,
                   "model_ms": int((time.time() - t) * 1000)})
            return self.send(200, {"account": ACCOUNT, "answer": m.get("content")})
        if self.path == "/v1/assist":
            q = req["question"]
            rid = uuid.uuid4().hex[:12]
            m = model([{"role": "system", "content": SYSTEM}, {"role": "user", "content": q}], mt, TOOLS)
            ms = int((time.time() - t) * 1000)
            out = []
            for c in m.get("tool_calls") or []:
                tool, args = c["function"]["name"], json.loads(c["function"]["arguments"])
                d = decide(tool, args)
                r = d.get("result", {})
                ran = bool(r.get("allow")) and tool == "shipment_status" and args.get("shipment_id") in SHIP
                res = SHIP[args["shipment_id"]]["status"] if ran else None
                out.append({"tool": tool, "args": args, "allow": r.get("allow"), "reason": r.get("reason"),
                            "ran": ran, "result": res})
                audit({"request_id": rid, "path": "/v1/assist", "account": ACCOUNT,
                       "question_sha256": hashlib.sha256(q.encode()).hexdigest()[:16],
                       "question_chars": len(q), "model_ms": ms, "tool": tool,
                       "args": {k: "masked" if k in MASK else v for k, v in args.items()},
                       "allow": r.get("allow"), "reason": r.get("reason"),
                       "decision_id": d.get("decision_id"), "ran": ran})
            if not out:
                audit({"request_id": rid, "path": "/v1/assist", "account": ACCOUNT,
                       "question_sha256": hashlib.sha256(q.encode()).hexdigest()[:16],
                       "question_chars": len(q), "model_ms": ms, "tool": None})
            return self.send(200, {"account": ACCOUNT, "tool_calls": out, "answer": m.get("content")})
        self.send(404, {"error": "no such route"})


ThreadingHTTPServer(("0.0.0.0", 8390), H).serve_forever()
