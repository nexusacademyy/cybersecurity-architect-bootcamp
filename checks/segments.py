#!/usr/bin/env python3
"""segments.py - the network half of the design, proven by knocking. For every
pair of services in DIFFERENT zones, the first tries to open a TCP connection to
the second, on every address it has. A crossing the model draws must connect;
any other crossing must not. The reverse of a drawn crossing is OPEN: a network
is two-way, so direction has to be enforced at the listener. Pairs inside one
zone are counted, not judged: that is the identity tier's job, not the network's."""
import json, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
subprocess.run(["toolchain/structurizr.sh", "export", "-w", "model/workspace.dsl",
                "-f", "json", "-o", ".sa-out"], check=True, capture_output=True)
ws = json.load(open(".sa-out/workspace.json"))
shutil.rmtree(".sa-out")
els = {c["id"]: c for s in ws["model"]["softwareSystems"] for c in s.get("containers", [])}
drawn = {(c["name"], els[r["destinationId"]]["name"]) for c in els.values()
         for r in c.get("relationships", []) if r["destinationId"] in els}
zone = {c["name"]: c.get("group") for c in els.values()}
S = json.load(open("network/segments.json"))["services"]
KNOCK = ("import socket,sys,json\nfrom concurrent.futures import ThreadPoolExecutor as T\n"
         "def k(t):\n for ip in t[1]:\n  try:\n   socket.create_connection((ip,t[2]),1).close();return t[0],1\n"
         "  except OSError: pass\n return t[0],0\nprint(json.dumps(dict(T(32).map(k,json.loads(sys.argv[1])))))")


def ips(n):
    r = subprocess.run(["docker", "inspect", "-f", "{{range .NetworkSettings.Networks}}{{.IPAddress}} {{end}}",
                        f"sa-{n}"], capture_output=True, text=True)
    return r.stdout.split()


addr = {n: ips(n) for n in S}
missing = [n for n in S if not addr[n]]
if missing:
    sys.exit(f"FAIL  not running: {' '.join('sa-' + n for n in missing)} - start the bench first")


def knock(src):
    tg = [[t, addr[t], S[t]["port"]] for t in S if t != src and zone[S[t]["model"]] != zone[S[src]["model"]]]
    r = subprocess.run(["docker", "exec", f"sa-{src}", "python3", "-c", KNOCK, json.dumps(tg)],
                       capture_output=True, text=True)
    return src, json.loads(r.stdout)


srcs = [n for n in S if S[n].get("knock", True)]
res = dict(ThreadPoolExecutor(8).map(knock, srcs))
fail = opn = blocked = ok = 0
for src in srcs:
    for dst, up in res[src].items():
        a, b = S[src]["model"], S[dst]["model"]
        if (a, b) in drawn:
            ok += up; fail += not up
            print(f"{'OK  ' if up else 'FAIL'}  {a} -> {b}: drawn, {'connects' if up else 'does NOT connect'}")
        elif up and (b, a) in drawn:
            opn += 1
            print(f"OPEN  {a} -> {b}: reverse of a drawn call, network allows it")
        elif up:
            fail += 1
            print(f"FAIL  {a} -> {b}: not drawn, but connects")
        else:
            blocked += 1
same = sum(1 for a in S for b in S if a != b and zone[S[a]["model"]] == zone[S[b]["model"]])
print(f"{'OK  ' if not fail else 'FAIL'}  crossings: {ok + fail + opn + blocked}   drawn: {ok}   "
      f"blocked: {blocked}   open: {opn}   failing: {fail}")
print(f"      same-zone pairs: {same}, not judged by the network")
sys.exit(1 if fail else 0)
