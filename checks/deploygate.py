#!/usr/bin/env python3
"""checks/deploygate.py - the gate prevents; this check DETECTS the path around it. It asks the LIVE
Docker engine for every running container of an image in supply-chain/images.conf, whoever started it.
D01 it was started from a digest, not a tag. D02 the digest it runs passes the gate's questions now."""
import subprocess, sys
from pathlib import Path

R = Path(__file__).resolve().parent.parent
bad = n = 0


def run(*a):
    return subprocess.run(list(a), cwd=R, capture_output=True, text=True)


def check(cid, ok, what):
    global bad, n
    n += 1
    bad += not ok
    print(f"{'PASS' if ok else 'FAIL'}  {cid}  {what}")


for line in (R / "supply-chain/images.conf").read_text().splitlines():
    if not line.strip() or line.startswith("#"):
        continue
    name, _, tag, repo = line.split("|")
    running = run("docker", "ps", "--format", "{{.Names}}").stdout.split()
    started = {n: run("docker", "inspect", "-f", "{{.Config.Image}}", n).stdout.strip() for n in running}
    mine = [(n, i) for n, i in started.items() if i.startswith((repo, tag.split(":")[0]))]
    for cname, image in mine:
        check("D01", "@sha256:" in image, f"{cname}: started from " + ("a digest" if "@sha256:" in image else "a TAG"))
        digest = run("docker", "inspect", "-f", "{{.Image}}", cname).stdout.strip()
        ok = run("sh", "deploy/gate.sh", name, f"{repo}@{digest}", "check").returncode == 0
        check("D02", ok, f"{cname}: running {digest[:19]} " + ("passes the gate" if ok else "FAILS the gate"))
print(f"deploygate: {n} checks, failing {bad}")
sys.exit(1 if bad else 0)
