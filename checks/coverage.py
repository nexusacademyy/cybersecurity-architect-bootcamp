#!/usr/bin/env python3
"""checks/coverage.py - judges coverage/map.yaml against the pinned releases in coverage/sources.conf.
FAIL: a technique that is not in the pinned ATT&CK release, or is revoked or deprecated there;
      a D3FEND id that does not exist; evidence that is not in this repository; a detection with no
      owner, source or status; a GAP with no record, or a record past its expiry date.
Verdicts: COVERED (something built prevents it AND something built detects it), PARTIAL (only one
of the two is built), GAP (nothing built - allowed only with an owned, dated record in gaps:).
Usage: coverage.py [--today YYYY-MM-DD] | find <technique> | tactics | detect"""
import datetime, json, subprocess, sys
from pathlib import Path

R = Path(__file__).resolve().parent.parent
YQ = "mikefarah/yq:4.53.6"
args = sys.argv[1:]
today = datetime.date.today().isoformat()
if args[:1] == ["--today"]:
    today, args = args[1], args[2:]
src = {l.split("|")[0]: l.split("|")[1] for l in (R / "coverage/sources.conf").read_text().splitlines()
       if l and not l.startswith("#")}


def load(name):
    return json.loads((R / f"coverage/data/{name}-{src[name]}.json").read_text())


def lst(x):
    return x if isinstance(x, list) else ([] if x is None else [x])


attack, byref = {}, {}
for o in load("attack")["objects"]:
    ext = [r["external_id"] for r in o.get("external_references", []) if r.get("source_name") == "mitre-attack"]
    if o["type"] == "attack-pattern" and ext:
        attack[ext[0]] = o
        byref[o["id"]] = ext[0]
revoked_by = {}
for o in load("attack")["objects"]:
    if o["type"] == "relationship" and o["relationship_type"] == "revoked-by":
        revoked_by[o["source_ref"]] = o["target_ref"]
graph = {n["@id"]: n for n in load("d3fend")["@graph"]}
d3 = {n["d3f:d3fend-id"]: n for n in graph.values() if n.get("d3f:d3fend-id")}


def tactic(nid, seen=()):
    n = graph.get(nid, {})
    for e in lst(n.get("d3f:enables")):
        return graph.get(e["@id"] if isinstance(e, dict) else e, {}).get("rdfs:label")
    for s in lst(n.get("rdfs:subClassOf")):
        sid = s["@id"] if isinstance(s, dict) else s
        if sid.startswith("d3f:") and sid not in seen:
            t = tactic(sid, seen + (nid,))
            if t:
                return t


if args[:1] == ["find"]:
    o = attack.get(args[1])
    if not o:
        sys.exit(print(f"{args[1]}: not in ATT&CK {src['attack']}") or 1)
    phases = ", ".join(p["phase_name"] for p in o.get("kill_chain_phases", []))
    print(f"{args[1]}  {o['name']}  (ATT&CK {src['attack']})\n  tactics: {phases}")
    if o.get("revoked"):
        new = byref.get(revoked_by.get(o["id"]), "?")
        print(f"  REVOKED - replaced by {new}  {attack[new]['name'] if new in attack else ''}")
    print(f"  deprecated: {'yes' if o.get('x_mitre_deprecated') else 'no'}")
    sys.exit()

y = subprocess.run(["docker", "run", "--rm", "-i", "--network", "none", YQ, "-o=json", "."],
                   stdin=open(R / "coverage/map.yaml"), capture_output=True, text=True)
if y.returncode:
    sys.exit(print("FAIL  coverage/map.yaml does not parse\n" + y.stderr) or 2)
m = json.loads(y.stdout)
rows, gaps = m.get("techniques") or [], {g["id"]: g for g in m.get("gaps") or []}

if args[:1] == ["tactics"]:
    count = {t: 0 for t in ("Model", "Harden", "Detect", "Isolate", "Deceive", "Evict", "Restore")}
    for r in rows:
        for i in r.get("d3fend") or []:
            if i in d3:
                count[tactic(d3[i]["@id"])] = count.get(tactic(d3[i]["@id"]), 0) + 1
    print(f"D3FEND {src['d3fend']} tactics named by the map's countermeasures:")
    for t, n in count.items():
        print(f"  {t:8} {n:2}  {'#' * n if n else '- none'}")
    sys.exit()

if args[:1] == ["detect"]:
    for r in rows:
        for d in r.get("detect") or []:
            print(f"{d.get('status', '?'):9} {r['id']:10} {d.get('owner', '?'):14} {d.get('signal', '?')[:60]}")
    sys.exit()

bad = cov = part = gap = 0
for r in rows:
    tid, why = r.get("id", "?"), []
    o = attack.get(tid)
    if not o:
        why.append(f"not in ATT&CK {src['attack']}")
    elif o.get("revoked"):
        why.append(f"revoked in ATT&CK {src['attack']} - replaced by {byref.get(revoked_by.get(o['id']), '?')}")
    elif o.get("x_mitre_deprecated"):
        why.append(f"deprecated in ATT&CK {src['attack']}")
    why += [f"D3FEND {i} - no such countermeasure in {src['d3fend']}" for i in r.get("d3fend") or [] if i not in d3]
    prevent = r.get("prevent") or []
    why += [f"evidence {p} - not in this repository" for p in prevent if not (R / p).exists()]
    det = r.get("detect") or []
    for d in det:
        miss = [k for k in ("signal", "source", "owner", "status") if not d.get(k)]
        why += [f"detection '{d.get('signal', '?')[:30]}' has no {', '.join(miss)}"] if miss else []
        if d.get("evidence") and not (R / d["evidence"]).exists():
            why.append(f"evidence {d['evidence']} - not in this repository")
    built_p = any((R / p).exists() for p in prevent)
    built_d = any(d.get("status") == "built" for d in det)
    verdict = "COVERED" if built_p and built_d else "PARTIAL" if built_p or built_d else "GAP"
    if verdict == "GAP":
        g = gaps.get(tid)
        if not g or not all(g.get(k) for k in ("owner", "reason", "expires")):
            why.append("GAP with no owned, dated record in gaps:")
        elif str(g["expires"]) < today:
            why.append(f"gap record expired {g['expires']}")
    cov, part, gap = cov + (verdict == "COVERED"), part + (verdict == "PARTIAL"), gap + (verdict == "GAP")
    name = o["name"] if o else "?"
    nd = f"{sum(d.get('status') == 'built' for d in det)}/{len(det)}"
    print(f"{'FAIL' if why else 'PASS'}  {tid:10} {name[:34]:34}  prevent {len(prevent)}  detect {nd}  {verdict}")
    for w in why:
        print(f"        {w}")
    bad += bool(why)
print(f"{len(rows)} techniques: covered {cov}, partial {part}, gap {gap} (recorded {len(gaps)}), failing {bad}")
sys.exit(1 if bad else 0)
