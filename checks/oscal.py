#!/usr/bin/env python3
"""oscal.py - read NIST's OSCAL SP 800-53 Rev.5 data as data (controls/data/, pinned in sources.conf).
  about            what the catalogue file holds
  show ID [--kestrel]  one control: statement with its parameters, assessment objectives, methods;
                   --kestrel fills in Kestrel's values from controls/params.yaml
  resolved         our MODERATE selection against NIST's own resolved-profile catalogue
  params           the organization-defined parameters of every id in controls/matrix.yaml"""
import collections, json, os, re, subprocess, sys, textwrap
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from nist import D, load, key, label
ver, idx, base = load()
cat = json.load(open(f"{D}/catalog-5.2.0.json"))["catalog"]
PARAMS = {p["id"]: p for c in idx.values() for p in c.get("params", [])}


def yaml(f):                           # the pinned yq, no network, as everywhere in this repository
    return json.loads(subprocess.run(["docker", "run", "--rm", "-i", "--network", "none", "mikefarah/yq:4.53.6",
                      "-o=json", "."], stdin=open(f), capture_output=True, text=True, check=True).stdout)


def text(p, given):                    # a parameter as the reader sees it, or Kestrel's value
    if p["id"] in given:
        v = given[p["id"]]
        return "<<" + ("; ".join(v) if isinstance(v, list) else v) + ">>"
    if "select" in p:
        how = p["select"].get("how-many", "one").replace("-", " ")
        return f"[Selection ({how}): " + "; ".join(p["select"]["choice"]) + "]"
    return f"[Assignment: {p.get('label', p['id'])}]"


def prose(parts, given, depth=0):
    for pt in parts:
        lab = next((x["value"] for x in pt.get("props", []) if x["name"] == "label"), "")
        s = re.sub(r"\{\{ insert: param, ([^ }]+) \}\}", lambda m: text(PARAMS[m[1]], given), pt.get("prose", ""))
        if s or lab:
            pad = "  " * (depth + 1)
            print(textwrap.fill((lab + " " if lab else "") + s, 96, initial_indent=pad, subsequent_indent=pad + "  "))
        prose(pt.get("parts", []), given, depth + 1)


def count(parts, name):
    return sum((p["name"] == name) + count(p.get("parts", []), name) for p in parts)


if __name__ == "__main__":
    cmd = sys.argv[1:2] or ["about"]
    if cmd == ["about"]:
        m = cat["metadata"]; ctl = [c for c in idx.values()]
        enh = [c for c in ctl if "." in c["id"]]
        wd = [c for c in ctl if any(p["name"] == "status" and p["value"] == "withdrawn" for p in c.get("props", []))]
        print(f"title          {m['title'][:70]}")
        print(f"version        {m['version']}   oscal-version {m['oscal-version']}   last-modified {m['last-modified'][:10]}")
        print(f"groups         {len(cat['groups'])} (the control families)")
        print(f"controls       {len(ctl) - len(enh)}   enhancements {len(enh)}   withdrawn {len(wd)}")
        kinds = collections.Counter(p["name"] for c in ctl for p in c.get("parts", []))
        print("parts          " + "  ".join(f"{k} {v}" for k, v in kinds.most_common(4)))
        print(f"parameters     {len(PARAMS)}")
    elif cmd == ["show"]:
        c = idx[key(sys.argv[2])]
        given = yaml("controls/params.yaml")["params"] if sys.argv[3:4] == ["--kestrel"] else {}
        given = {k: v for row in given.values() for k, v in row.items()} if given else {}
        print(f"{sys.argv[2]}  {c['title']}   params: {' '.join(p['id'] for p in c.get('params', [])) or 'none'}")
        prose([p for p in c["parts"] if p["name"] == "statement"], given)
        obj = [p for p in c["parts"] if p["name"] == "assessment-objective"]
        how = [x["value"] for p in c["parts"] if p["name"] == "assessment-method"
               for x in p.get("props", []) if x["name"] == "method"]
        print(f"  assessment objectives: {count(obj, 'assessment-objective')}   methods: {' '.join(how)}")
    elif cmd == ["resolved"]:
        res = json.load(open(f"{D}/resolved-5.2.0.json"))["catalog"]
        got = set()
        def walk(cs):
            for x in cs:
                got.add(x["id"]); walk(x.get("controls", []))
        for g in res["groups"]:
            walk(g.get("controls", []))
        print(f"profile  moderate-5.2.0.json     with-ids: {len(base['moderate'])}")
        print(f"NIST     resolved-5.2.0.json     controls: {len(got)}")
        print(f"only in the profile: {len(base['moderate'] - got)}   only in NIST's resolution: {len(got - base['moderate'])}")
    elif cmd == ["params"]:
        rows = yaml("controls/matrix.yaml")["rows"]
        ids = sorted({i for r in rows for i in r["nist"]}, key=lambda i: (i[:2], key(i)))
        n = 0
        for i in ids:
            ps = [p for p in idx[key(i)].get("params", []) if not re.search(r"_prm_\d", p["id"])]
            n += len(ps)
            ns = [p["id"] for p in ps]
            print(f"{i:<9} {len(ps):>2}  " + " ".join(ns if len(ns) < 4 else [ns[0], "...", ns[-1]]))
        legacy = sum(1 for i in ids for p in idx[key(i)].get("params", []) if re.search(r"_prm_\d", p["id"]))
        print(f"ids: {len(ids)}   organization-defined parameters: {n}   older _prm_ duplicates skipped: {legacy}")
