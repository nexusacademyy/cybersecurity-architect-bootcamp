#!/usr/bin/env python3
"""checks/signing.py - asks the LIVE bench registry. G01 the private key is not in the repository.
G02 each recorded digest verifies with the committed public key. G03 its SBOM attestation verifies
and describes that same digest. G04 the release tag in the registry still points at that digest."""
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


tracked = run("git", "ls-files").stdout.split()
check("G01", not any(f.endswith(".key") or "/.keys/" in f for f in tracked)
      and run("git", "check-ignore", "-q", "supply-chain/.keys/cosign.key").returncode == 0,
      "private key is not tracked and is ignored")
digests = dict(l.split("|") for l in (R / "supply-chain/digests.conf").read_text().split())
for line in (R / "supply-chain/images.conf").read_text().splitlines():
    if not line.strip() or line.startswith("#"):
        continue
    name, _, tag, repo = line.split("|")
    ref = digests.get(name, "")
    check("G02", run("sh", "supply-chain/verify.sh", name).returncode == 0, f"{name}: recorded digest is signed")
    a = run("sh", "supply-chain/attest.sh", name, "verify")
    check("G03", a.returncode == 0 and ref.split("@")[-1][:19] in a.stdout, f"{name}: SBOM attestation names that digest")
    host, path = repo.split("/", 1)
    hdr = run("curl", "-s", "-I", "-H", "Accept: application/vnd.oci.image.index.v1+json",
              "-H", "Accept: application/vnd.oci.image.manifest.v1+json",
              "-H", "Accept: application/vnd.docker.distribution.manifest.v2+json",
              f"http://{host}/v2/{path}/manifests/{tag.split(':')[1]}").stdout
    now = next((l.split(":", 1)[1].strip() for l in hdr.splitlines() if l.lower().startswith("docker-content-digest")), "")
    ok = now == ref.split("@")[-1]
    check("G04", ok, f"{name}: release tag points at the recorded digest" + ("" if ok else f" (tag -> {now[:19]})"))
print(f"signing: {n} checks, failing {bad}")
sys.exit(1 if bad else 0)
