#!/usr/bin/env python3
"""checks/ai.py - the model tier as deployed must match ADR-0033. Reads Docker's own record
of the bench (docker inspect), hashes the model file, and knocks on the gateway with no key."""
import datetime, hashlib, json, os, re, subprocess, sys, urllib.error, urllib.request
lock = dict(l.split(":", 1) for l in open("ai/model.lock") if l[0] != "#")
lock = {k.strip(): v.strip() for k, v in lock.items()}
fails = 0


def say(ok, text):
    global fails
    fails += not ok
    print(("OK    " if ok else "FAIL  ") + text)


def inspect(name):
    r = subprocess.run(["docker", "inspect", name], capture_output=True, text=True)
    return json.loads(r.stdout)[0] if r.returncode == 0 else None


llm, gw = inspect("sa-llm"), inspect("sa-ai-gw")
if not llm or not gw:
    print("FAIL  bench not running: sh ai/bench.sh up"); sys.exit(1)
src = [m["Source"] for m in llm["Mounts"] if m["Destination"] == "/models"][0]
h = hashlib.sha256()
with open(f"{src}/{lock['model']}", "rb") as f:
    for b in iter(lambda: f.read(1 << 20), b""):
        h.update(b)
say(h.hexdigest() == lock["sha256"], f"AI01 model file matches model.lock  {h.hexdigest()[:16]}")
say(llm["Config"]["Image"] == lock["server"], f"AI02 model server is the pinned image")
nets = llm["NetworkSettings"]["Networks"]
internal = {n: inspect(n)["Internal"] if inspect(n) else None for n in nets}
bad = [n for n, i in internal.items() if not i]
say(not bad, "AI03 model on internal networks only  " + (f"not internal: {bad}" if bad else " ".join(nets)))
pub = [f"{p} -> {b[0]['HostIp']}:{b[0]['HostPort']}" for p, b in (llm["NetworkSettings"]["Ports"] or {}).items() if b]
say(not pub, "AI04 model publishes no port to the host  " + (" ".join(pub) if pub else ""))
ro = all(not m["RW"] for m in llm["Mounts"])
say(ro, "AI05 model files mounted read-only")
gp = [b["HostIp"] for bs in (gw["NetworkSettings"]["Ports"] or {}).values() if bs for b in bs]
say(gp == ["127.0.0.1"], f"AI06 gateway published on loopback only  {gp}")
try:
    urllib.request.urlopen(urllib.request.Request("http://127.0.0.1:8390/v1/chat", b"{}"), timeout=5)
    code = 200
except urllib.error.HTTPError as e:
    code = e.code
say(code == 401, f"AI07 gateway refuses a call with no key  HTTP {code}")
inc = open("ai/INCIDENT.md").read() if os.path.exists("ai/INCIDENT.md") else ""
m = re.search(r"switch last tested: (\d{4}-\d{2}-\d{2})", inc)
log = [json.loads(l) for l in open("ai/.bench/audit.jsonl")] if os.path.exists("ai/.bench/audit.jsonl") else []
offs = {e["time"][:10] for e in log if e.get("event") == "tools switch" and e.get("state") == "off"}
age = (datetime.date.today() - datetime.date.fromisoformat(m[1])).days if m else None
say(bool(m) and m[1] in offs and age <= 30,
    f"AI08 switch test in ai/INCIDENT.md is on the log, within 30 days  {m[1] if m else 'none'}")
print(f"ai checks: 8   failing: {fails}")
sys.exit(1 if fails else 0)
