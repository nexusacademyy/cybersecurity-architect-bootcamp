#!/usr/bin/env python3
"""checks/restore.py - a backup is a design claim until a restore proves it. Asks the LIVE store.
R01 every service in resilience/objectives.conf has an RPO, an RTO, a test interval and an owner.
R02 the latest snapshot is younger than the RPO.
R03 the backup client cannot delete from the store (probe: upload one blob, ask to delete it).
R04 the last restore test on record is within the test interval, matched, and ran inside the RTO.
R05 the backup repository key is not tracked and is ignored.
Usage: restore.py [--today YYYY-MM-DD]"""
import datetime, json, subprocess, sys
from pathlib import Path

R = Path(__file__).resolve().parent.parent
S = R / "resilience"
now = datetime.datetime.now(datetime.timezone.utc)
if sys.argv[1:2] == ["--today"]:
    now = datetime.datetime.fromisoformat(sys.argv[2] + "T12:00:00+00:00")
bad = n = 0
H = {"h": 3600, "d": 86400}


def check(cid, ok, what):
    global bad, n
    n += 1
    bad += not ok
    print(f"{'PASS' if ok else 'FAIL'}  {cid}  {what}")


def secs(v):
    return int(v[:-1]) * H[v[-1]]


def age(s):
    s = int(s)
    return f"{s // 86400} d" if s >= 86400 else f"{s // 3600} h" if s >= 3600 else f"{s // 60} min"


def run(*a):
    return subprocess.run(list(a), cwd=R, capture_output=True, text=True)


rows = [l.split("|") for l in (S / "objectives.conf").read_text().splitlines() if l and not l.startswith("#")]
check("R01", rows and all(len(r) == 5 and all(r) for r in rows),
      f"objectives for {len(rows)} service(s): " + ", ".join(f"{r[0]} RPO {r[1]} RTO {r[2]}" for r in rows))
svc, rpo, rto, every, owner = rows[0]
snaps = run("sh", "resilience/restic.sh", "snapshots", "--json")
snap = json.loads(snaps.stdout or "[]")
if snap:
    t = datetime.datetime.fromisoformat(snap[-1]["time"][:19] + "+00:00")
    a = (now - t).total_seconds()
    check("R02", a < secs(rpo), f"latest snapshot {snap[-1]['short_id']} is {age(max(a, 0))} old (RPO {rpo})")
else:
    check("R02", False, f"no snapshot in the store (RPO {rpo})")
p = run("docker", "run", "--rm", "--network", "sa-backup-net", "-v", f"{S}/probe.py:/p.py:ro",
        "python:3.12-alpine", "python3", "/p.py", "http://sa-backup-store:8000/kestrel")
code = p.stdout.strip() or "no answer"
check("R03", code == "403", f"store answered a delete with {code} ({'refused' if code == '403' else 'NOT refused'})")
log = S / "restore-tests.log"
last = log.read_text().strip().splitlines()[-1].split("|") if log.exists() and log.read_text().strip() else None
if not last:
    check("R04", False, "no restore test on record")
else:
    days = (now.date() - datetime.date.fromisoformat(last[0])).days
    ok = days * 86400 < secs(every) and last[3] == "checksum match" and last[5] == "PASS" and int(last[4][:-1]) < secs(rto)
    check("R04", ok, f"last restore test {last[0]}, {days} d ago (every {every}): {last[5]}, {last[3]}, "
                     f"took {last[4]} (RTO {rto})")
tracked = run("git", "ls-files", "resilience").stdout.split()
check("R05", not any("/.keys/" in f for f in tracked)
      and run("git", "check-ignore", "-q", "resilience/.keys/restic.pass").returncode == 0,
      "backup repository key is not tracked and is ignored")
print(f"{n} checks, failing {bad}")
sys.exit(1 if bad else 0)
