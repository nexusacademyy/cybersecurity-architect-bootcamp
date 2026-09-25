#!/usr/bin/env python3
"""plan.py [FILE] [--show ADDRESS] - the resource changes in a plan's JSON,
one line each; --show prints one resource's planned values and what is
still unknown until apply."""
import json, sys, textwrap
f = sys.argv[1] if sys.argv[1:] and not sys.argv[1].startswith("--") else "scanners/out/plan.json"
d = json.load(open(f))
rc = d["resource_changes"]
show = sys.argv[sys.argv.index("--show") + 1] if "--show" in sys.argv else None
if show:
    r = next(r for r in rc if r["address"] == show)
    a = {k: v for k, v in r["change"]["after"].items() if v not in (None, [], {}) and k != "tags_all"}
    print(f"address: {r['address']}\nmodule:  {r.get('module_address', '(root)')}")
    for k, v in a.items():
        print(f"  {k} = {json.dumps(v)}"[:98])
    u = [k for k, v in r["change"]["after_unknown"].items() if v is True]
    print("\n".join(textwrap.wrap(f"unknown until apply ({len(u)}): " + ", ".join(u), 96)))
    sys.exit(0)
print(f"plan by {d['terraform_version']}: {len(rc)} resource changes")
for r in rc:
    print(f"  {'+'.join(r['change']['actions']):<7} {r['address']}"[:98])
