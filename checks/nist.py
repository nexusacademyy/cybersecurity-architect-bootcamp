#!/usr/bin/env python3
"""nist.py - look a control up in the pinned SP 800-53 Rev.5 catalogue (controls/data/).
Usage: python3 checks/nist.py SC-8 IA-9 ...   prints title, status and baselines."""
import json, os, re, sys
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "controls", "data")
LEVELS = ("low", "moderate", "high")


def key(label):                      # "SC-8(1)" -> "sc-8.1"
    m = re.fullmatch(r"([A-Z]{2})-(\d+)(?:\((\d+)\))?", label.strip())
    return m and f"{m[1].lower()}-{int(m[2])}" + (f".{int(m[3])}" if m[3] else "")


def label(k):                        # "sc-8.1" -> "SC-8(1)"
    f, n = k.split("-"); n, _, e = n.partition(".")
    return f"{f.upper()}-{n}" + (f"({e})" if e else "")


def load():
    cat, idx = json.load(open(f"{D}/catalog-5.2.0.json"))["catalog"], {}
    def walk(cs):
        for c in cs:
            idx[c["id"]] = c; walk(c.get("controls", []))
    for g in cat["groups"]:
        walk(g.get("controls", []))
    base = {lv: {i for inc in json.load(open(f"{D}/{lv}-5.2.0.json"))["profile"]["imports"][0]["include-controls"]
                 for i in inc["with-ids"]} for lv in LEVELS}
    return cat["metadata"]["version"], idx, base


def status(c):
    st = next((p["value"] for p in c.get("props", []) if p["name"] == "status"), "active")
    into = [label(l["href"][1:]) for l in c.get("links", []) if l.get("rel") in ("incorporated-into", "moved-to")]
    return st, into


if __name__ == "__main__":
    ver, idx, base = load()
    for a in sys.argv[1:]:
        k = key(a); c = idx.get(k or "")
        if not c:
            print(f"{a:<9} not in SP 800-53 Rev.5 {ver}"); continue
        st, into = status(c)
        if st == "withdrawn":
            print(f"{a:<9} {c['title']}  WITHDRAWN -> incorporated into {', '.join(into)}"); continue
        lv = [l.upper() for l in LEVELS if k in base[l]]
        print(f"{a:<9} {c['title']:<44} baselines: {' '.join(lv) or 'none'}")
