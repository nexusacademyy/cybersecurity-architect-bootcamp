#!/usr/bin/env python3
"""review.py - Kestrel's architecture review checklist on a design branch. An item fires
when the branch changes a path in its `when` list (git diff BASE...HEAD, committed work
only). A fired `check` must pass; a fired `ask` needs an answer line `RVnn: ...` in
review/records/<branch>.md, committed on the branch. Either one missing = the review fails and merge.sh refuses."""
import json, re, subprocess, sys
from pathlib import Path
ck, args = json.loads(sys.argv[1]), sys.argv[2:]
base = args[args.index("--base") + 1] if "--base" in args else "main"


def git(*a):
    return subprocess.run(["git", *a], capture_output=True, text=True).stdout.strip()


if args[:1] == ["carried"]:
    sys.exit(subprocess.run(["sh", "review/carried.sh"]).returncode)
branch = git("rev-parse", "--abbrev-ref", "HEAD")
changed = [f for f in git("diff", "--name-only", f"{base}...HEAD").splitlines()
           if f and not f.startswith("review/records/")]
rec = Path("review/records") / (branch.replace("/", "-") + ".md")
print(f"review {branch} against {base}: {len(changed)} design files changed")
if not changed:
    print("nothing to review")
    sys.exit(0)
answers, text = {}, git("show", f"HEAD:{rec}")      # the record counts once committed
if text:
    for line in text.splitlines():
        m = re.match(r"^(RV\d\d):\s*(\S.*)$", line)
        if m:
            answers[m[1]] = m[2]
fired = [i for i in ck["items"]
         if any(w == "*" or f.startswith(w) for w in i["when"] for f in changed)]
fail = 0
for i in fired:
    if i.get("check"):
        r = subprocess.run(i["check"], shell=True, capture_output=True, text=True)
        print(f"{'PASS' if r.returncode == 0 else 'FAIL':<9}{i['id']}  check: {i['check']}")
        if r.returncode:
            fail += 1
            for line in (r.stdout + r.stderr).splitlines():
                if line.lstrip().startswith("FAIL"):
                    print(f"           {line.strip()}"[:98])
    if i.get("ask"):
        a = answers.get(i["id"])
        print(f"{'ANSWERED' if a else 'ASKED':<9}{i['id']}  {i['ask']}"[:98])
        fail += not a
print(f"items fired: {len(fired)} of {len(ck['items'])}   failing: {fail}   record: "
      f"{rec if text else 'none committed'}")
print("REVIEW PASSED" if not fail else "REVIEW FAILED - not ready to merge")
sys.exit(1 if fail else 0)
