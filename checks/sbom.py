#!/usr/bin/env python3
"""checks/sbom.py - every image in supply-chain/images.conf has a CycloneDX SBOM that was made by the
pinned Syft, describes the image built NOW (same image ID), and lists every pinned requirement."""
import json, subprocess, sys
from pathlib import Path

R = Path(__file__).resolve().parent.parent
pin = next(l.split("|")[2] for l in (R / "toolchain/pins.txt").read_text().splitlines() if l.startswith("syft|"))
bad = n = 0


def check(cid, ok, what):
    global bad, n
    n += 1
    bad += not ok
    print(f"{'PASS' if ok else 'FAIL'}  {cid}  {what}")


for line in (R / "supply-chain/images.conf").read_text().splitlines():
    if not line.strip() or line.startswith("#"):
        continue
    name, ctx, tag, _ = line.split("|")
    f = R / "supply-chain/sbom" / f"{name}.cdx.json"
    check("S01", f.exists(), f"{name}: has an SBOM")
    if not f.exists():
        continue
    b = json.loads(f.read_text())
    check("S02", b.get("bomFormat") == "CycloneDX" and b.get("specVersion") == "1.7", f"{name}: CycloneDX 1.7")
    tools = [t.get("version") for t in b["metadata"]["tools"]["components"] if t.get("name") == "syft"]
    check("S03", tools == [pin], f"{name}: made by the pinned Syft {pin}")
    img = subprocess.run(["docker", "image", "inspect", "-f", "{{.Id}}", tag], capture_output=True, text=True).stdout.strip()
    said = b["metadata"]["component"].get("version", "")
    check("S04", said == img, f"{name}: describes the image built now"
          + ("" if said == img else f" (SBOM {said[7:19]}, image {img[7:19]})"))
    have = {(c["name"].lower(), c.get("version")) for c in b.get("components", [])}
    reqs = [r.split("==") for r in (R / ctx / "requirements.txt").read_text().split() if "==" in r]
    miss = [f"{p}=={v}" for p, v in reqs if (p.lower(), v) not in have]
    check("S05", not miss, f"{name}: lists all {len(reqs)} pinned requirements" + (f" (missing {', '.join(miss)})" if miss else ""))
print(f"sbom: {n} checks, failing {bad}")
sys.exit(1 if bad else 0)
