#!/usr/bin/env python3
"""checks/vulns.py - V01: the Grype gate passes for every image's committed SBOM.
V02: every ignore rule in supply-chain/grype.yaml is an exception with an owner and a review date
that has not passed. An ignore rule without them is a finding somebody decided not to see."""
import datetime, re, subprocess, sys
from pathlib import Path

R = Path(__file__).resolve().parent.parent
bad = n = 0


def check(cid, ok, what):
    global bad, n
    n += 1
    bad += not ok
    print(f"{'PASS' if ok else 'FAIL'}  {cid}  {what}")


for line in (R / "supply-chain/images.conf").read_text().splitlines():
    if line.strip() and not line.startswith("#"):
        name = line.split("|")[0]
        rc = subprocess.run(["sh", str(R / "supply-chain/scan.sh"), name, "gate"], capture_output=True).returncode
        check("V01", rc == 0, f"{name}: gate passes (exit code {rc})")
today = datetime.date.today().isoformat()
reasons = re.findall(r'reason: "([^"]*)"', (R / "supply-chain/grype.yaml").read_text())
for r in reasons:
    m = re.search(r"owner=(\S+) review-by=(\d{4}-\d\d-\d\d)", r)
    check("V02", bool(m) and m.group(2) >= today,
          f"ignore rule has an owner and a review date not passed ({m.group(1) + ' ' + m.group(2) if m else 'missing'})")
if not reasons:
    check("V02", True, "no ignore rules")
print(f"vulns: {n} checks, failing {bad}")
sys.exit(1 if bad else 0)
