#!/usr/bin/env python3
"""all.py [GROUP ...] - runs every check listed in checks/all.conf and says which did NOT run.
A live check runs only while its bench container is up; otherwise it is NOT RUN, never a pass.
With no GROUP it runs them all and writes review/evidence/checks-DATE.txt, naming the commit."""
import datetime, subprocess, sys, time
from pathlib import Path
rows = [l.split("|") for l in Path("checks/all.conf").read_text().splitlines()
        if l.strip() and not l.startswith("#")]
want = sys.argv[1:] or sorted({r[0] for r in rows}, key=["design", "controls", "build", "live"].index)
up = lambda c: subprocess.run(["docker", "inspect", "-f", "{{.State.Running}}", c],
                              capture_output=True, text=True).stdout.strip() == "true"
out, n = [], {"PASS": 0, "FAIL": 0, "NOT RUN": 0}
for g, name, cmd, bench, how in rows:
    if g not in want:
        continue
    if bench != "-" and not up(bench):
        line = f"NOT RUN  {g:<8} {name:<12}        needs {bench}: {how}"
        n["NOT RUN"] += 1
    else:
        t = time.time()
        r = subprocess.run(["sh", "-c", cmd], capture_output=True, text=True)
        last = ([x for x in (r.stdout + r.stderr).splitlines() if x.strip()] or ["(no output)"])[-1]
        tag = "PASS" if r.returncode == 0 else "FAIL"
        n[tag] += 1
        line = f"{tag:<8} {g:<8} {name:<12} {time.time() - t:5.1f}s  {' '.join(last.split())}"
    print(line[:98], flush=True); out.append(line)
ran = n["PASS"] + n["FAIL"]
summary = (f"ran {ran} of {ran + n['NOT RUN']}: pass {n['PASS']}  fail {n['FAIL']}  "
           f"not run {n['NOT RUN']} - a check that did not run is not a pass")
print(summary)
if not sys.argv[1:]:
    head = subprocess.run(["git", "rev-parse", "--short", "HEAD"], capture_output=True, text=True).stdout.strip()
    dirty = len(subprocess.run(["git", "status", "--short"], capture_output=True, text=True).stdout.splitlines())
    day = datetime.date.today().isoformat()
    ev = Path(f"review/evidence/checks-{day}.txt")
    ev.parent.mkdir(parents=True, exist_ok=True)
    ev.write_text(f"# every check in checks/all.conf - Kestrel Freight (fictional)\n"
                  f"commit: {head}   uncommitted files: {dirty}   run: {day}\n"
                  + "\n".join(out) + "\n" + summary + "\n")
    print(f"evidence: {ev}  (commit {head}, uncommitted files: {dirty})")
sys.exit(1 if n["FAIL"] else 0)
