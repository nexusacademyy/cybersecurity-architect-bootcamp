#!/usr/bin/env python3
"""check.py - does oscal/component-definitions/kestrel say something true?
FAIL: a control-id that is not in the catalogue trestle imported, a parameter that control does not
have, a register control missing from the definition. OPEN: a component with no container of that
name in model/workspace.dsl.   show "<component>": one component's requirements."""
import json, re, sys, textwrap
reg = json.loads(sys.argv[1])
cd = json.load(open("oscal/component-definitions/kestrel/component-definition.json"))["component-definition"]
cat, idx = json.load(open("oscal/catalogs/nist-800-53/catalog.json"))["catalog"], {}
def walk(cs):
    for c in cs:
        idx[c["id"]] = c; walk(c.get("controls", []))
for g in cat["groups"]:
    walk(g.get("controls", []))
dsl = set(re.findall(r'container "([^"]+)"', open("model/workspace.dsl").read()))
kc = lambda r: next(p["value"] for p in r["props"] if p["name"] == "kestrel-control")
if sys.argv[2:3] == ["show"]:
    comp = next(c for c in cd["components"] if c["title"] == sys.argv[3])
    print(f"{comp['title']}  ({comp['type']})  uuid {comp['uuid'][:8]}...")
    for r in comp["control-implementations"][0]["implemented-requirements"]:
        print(f"  {kc(r)}  {r['control-id']:<8} parameter values: {len(r.get('set-parameters', []))}")
        for s in r.get("set-parameters", []):
            print(textwrap.fill(f"{s['param-id']} = {'; '.join(s['values'])}", 96,
                                initial_indent=" " * 17, subsequent_indent=" " * 19))
    sys.exit(0)
seen, req, ok, opn, fail = set(), 0, 0, 0, 0
for comp in cd["components"]:
    rs = comp["control-implementations"][0]["implemented-requirements"]
    bad, par = [r["control-id"] for r in rs if r["control-id"] not in idx], []
    for r in rs:
        seen.add(kc(r)); ps = {p["id"] for p in idx.get(r["control-id"], {}).get("params", [])}
        par += [s["param-id"] for s in r.get("set-parameters", []) if r["control-id"] in idx and s["param-id"] not in ps]
    req += len(rs); ok += len(rs) - len(bad); fail += bool(bad or par)
    ctl = " ".join(sorted({kc(r) for r in rs}))
    print(f"{'FAIL' if bad or par else 'PASS'}  {comp['title']:<20} requirements: {len(rs)}   {ctl}")
    if bad:
        print(f"        not in the catalogue: {' '.join(bad)}")
    if par:
        print(f"        not a parameter of that control: {' '.join(par)}")
for comp in cd["components"]:
    if comp["title"] not in dsl:
        opn += 1; print(f"OPEN  {comp['title']:<20} no container of that name in model/workspace.dsl")
for c in reg["controls"]:
    if c["id"] not in seen:
        fail += 1; print(f"FAIL  {c['id']} {c['name']} - in the register, not in the definition")
print(f"components: {len(cd['components'])}   requirements: {req}   in the catalogue: {ok}   open: {opn}   failing: {fail}")
sys.exit(1 if fail else 0)
