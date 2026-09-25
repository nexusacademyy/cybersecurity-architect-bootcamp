#!/usr/bin/env python3
"""egress.py - the egress design, checked on the running bench.
E01 the proxy's config is exactly what the allowlist generates (no hand edits)
E02 every allowed name answers through the proxy, from the Partner Exchange
E03 a name NOT on the list is refused by the proxy (the host itself is up)
E04 the Partner Exchange has no way out of its own, without the proxy"""
import json, subprocess, sys
A = json.load(open("egress/allowlist.json"))["allow"]
bad = 0


def say(ok, msg):
    global bad
    bad += not ok
    print(f"{'OK  ' if ok else 'FAIL'}  {msg}")


def call(url, proxy=True):
    cmd = ["docker", "exec", "sa-exchange", "python3", "/repo/network/call.py", url]
    return subprocess.run(cmd + (["--proxy", "http://sa-egress:3128"] if proxy else []),
                          capture_output=True, text=True).stdout.strip()


gen = subprocess.run(["python3", "egress/render.py", "--stdout"], capture_output=True, text=True).stdout
say(gen == open("egress/envoy.yaml").read(), "E01 envoy.yaml is generated from allowlist.json, unedited")
for a in A:
    r = call(f"http://{a['host']}:{a['port']}/")
    say(r.startswith("200 "), f"E02 {a['host']}: {r[:3]} through the proxy")
r = call("http://files.unlisted.example:8080/")
say(r.startswith("403 "), f"E03 files.unlisted.example: {r[:3]} through the proxy")
r = call(f"http://{A[0]['host']}:{A[0]['port']}/", proxy=False)
say(not r[:1].isdigit(), f"E04 without the proxy: {r[:44]}")
print(f"{'OK  ' if not bad else 'FAIL'}  checks: 4   failing: {bad}   allowed names: {len(A)}")
sys.exit(1 if bad else 0)
