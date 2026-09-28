#!/usr/bin/env python3
"""obligations.py - controls/obligations.yaml: every law that could reach the platform.
FAIL: a missing field; applies not yes/no/open; a no or an open with no trigger (what would
change the answer); driver D5 in attributes/profile.yaml still deferred."""
import json, sys
ob, prof = (json.loads(a) for a in sys.argv[1:3])
NEED = ("law", "applies", "basis", "who_decides", "consequence", "owner")
fail = 0
for r in ob["rows"]:
    bad = [f"missing {k}" for k in NEED if not str(r.get(k) or "").strip()]
    if r.get("applies") not in ("yes", "no", "open"):
        bad.append(f"applies '{r.get('applies')}' - yes, no or open")
    elif r["applies"] != "yes" and not r.get("trigger"):
        bad.append(f"applies {r['applies']} but no trigger says what would change it")
    fail += bool(bad)
    print(f"{'FAIL' if bad else 'PASS'}  {r.get('law', '?'):<20} {str(r.get('applies')):<5} "
          f"decides: {r.get('who_decides', '-'):<9} " + ("; ".join(bad) or f"owner: {r['owner']}"))
d5 = next(d for d in prof["drivers"] if d["id"] == "D5")
if d5.get("deferred"):
    fail += 1
    print(f"FAIL  D5 {d5['name']} - profile {prof['version']} still says deferred")
print(f"obligations {ob['obligations']}   laws: {len(ob['rows'])}   failing: {fail}")
sys.exit(1 if fail else 0)
