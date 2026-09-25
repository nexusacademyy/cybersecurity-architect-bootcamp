"""traceability.py - controls/register.yaml against attributes/profile.yaml and the model.
FAIL: a control that serves no attribute, or names one the profile does not have,
      or sits in a place the model does not have (unless it is only proposed).
OPEN: an attribute no control serves yet, and a control that is only proposed.
"""
import json, re, sys
prof, reg = json.loads(sys.argv[1]), json.loads(sys.argv[2])
attrs = {a["id"]: a for a in prof["attributes"]}
drivers = {d["id"]: d["name"] for d in prof["drivers"]}
places = set(re.findall(r'container "([^"]+)"', open("model/workspace.dsl").read()))
ctrls = reg["controls"]
if sys.argv[3:] == ["--matrix"]:
    for a in attrs.values():
        by = [c["id"] + ("*" if c.get("status") else "") for c in ctrls if a["id"] in c["serves"]]
        print(f"{a['driver']}  {a['id']} {a['name']:<13}<- {' '.join(by) or '-':<16}owner: {a['owner']}")
    sys.exit(0)
fail = opened = 0
for c in ctrls:
    bad = [f"serves {x}, not in profile {prof['version']}" for x in c["serves"] if x not in attrs]
    if not c["serves"]:
        bad.append("serves no business attribute")
    if c["where"] not in places and not c.get("status"):
        bad.append(f"'{c['where']}' is not in the model")
    tag = "FAIL" if bad else ("OPEN" if c.get("status") else "PASS")
    fail += bool(bad); opened += tag == "OPEN"
    up = sorted({attrs[x]["driver"] for x in c["serves"] if x in attrs})
    why = "; ".join(bad) if bad else c.get("status") or ""
    print(f"{tag}  {c['id']} {c['name']:<36}-> {' '.join(c['serves']) or '-':<6}-> {' '.join(up) or '-':<6}{why}")
for a in attrs.values():
    if not any(a["id"] in c["serves"] for c in ctrls):
        opened += 1
        print(f"OPEN  {a['id']} {a['name']} ({a['driver']}) - no control serves it yet")
print(f"controls: {len(ctrls)}   failing: {fail}   open: {opened}   profile {prof['version']}")
sys.exit(1 if fail else 0)
