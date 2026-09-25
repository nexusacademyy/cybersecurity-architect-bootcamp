"""attributes.py - rules for attributes/profile.yaml (called by checks/attributes.sh).
Every attribute: a driver that exists, what it means, a measure, a target, an owner.
Every driver: at least one attribute, or an explicit deferral (reported as OPEN).
Any change since the last commit needs a new version and a changes entry for it.
"""
import json, sys
now, old = json.loads(sys.argv[1]), json.loads(sys.argv[2])
NEED = ("means", "measure", "target", "owner")
drivers = {d["id"]: d for d in now["drivers"]}
fail = opened = 0
for a in now["attributes"]:
    gaps = [k for k in NEED if a.get(k) is None or not str(a[k]).strip()]
    if a.get("driver") not in drivers:
        gaps.append("driver " + str(a.get("driver")) + " does not exist")
    tag = "FAIL" if gaps else "PASS"
    fail += bool(gaps)
    print(f"{tag}  {a['id']} {a['name']:<13} {a.get('driver')}  " + ("missing: " + ", ".join(gaps) if gaps else "measure, target, owner"))
for d in now["drivers"]:
    if not any(a.get("driver") == d["id"] for a in now["attributes"]):
        if d.get("deferred"):
            opened += 1
            print(f"OPEN  {d['id']} {d['name']} - deferred: {d['deferred']}")
        else:
            fail += 1
            print(f"FAIL  {d['id']} {d['name']} - no attribute serves this driver")
v = str(now.get("version"))
if v not in [str(c.get("version")) for c in now.get("changes", [])]:
    fail += 1
    print(f"FAIL  version {v} has no entry under changes")
if old:
    strip = lambda p: {k: p[k] for k in p if k not in ("version", "changes")}
    old_attrs = {a["id"]: a for a in old["attributes"]}
    moved = [f"{a['id']}.{k}" for a in now["attributes"] for k in a
             if a["id"] in old_attrs and old_attrs[a["id"]].get(k) != a[k]]
    if strip(now) != strip(old) and v == str(old.get("version")):
        fail += 1
        print(f"FAIL  profile changed since the last commit ({', '.join(moved) or 'drivers or attributes'}) but version is still {v}")
print(f"profile {v}   attributes: {len(now['attributes'])}   failing: {fail}   open: {opened}")
sys.exit(1 if fail else 0)
