#!/usr/bin/env python3
"""inventory.py <name> [pypi | find <text>] - reads supply-chain/sbom/<name>.cdx.json."""
import json, sys
from collections import Counter
from pathlib import Path

name, mode = sys.argv[1], (sys.argv[2] if len(sys.argv) > 2 else "summary")
b = json.loads((Path(__file__).resolve().parent / "sbom" / f"{name}.cdx.json").read_text())
comps = b["components"]
if mode == "summary":
    m = b["metadata"]
    print(f"format {b['bomFormat']} {b['specVersion']}   describes {m['component']['name']} {m['component']['version'][:19]}")
    print(f"made by {m['tools']['components'][0]['name']} {m['tools']['components'][0]['version']}   components: {len(comps)}")
    for t, k in Counter(c.get("purl", "no purl").split("/")[0] for c in comps).most_common():
        print(f"  {t:<12} {k}")
elif mode == "pypi":
    for c in comps:
        if c.get("purl", "").startswith("pkg:pypi/"):
            print(f"  {c['name']:<13} {c['version']:<8} {c['purl']}")
elif mode == "find":
    hits = [c["name"] for c in comps if sys.argv[3] in json.dumps(c)]
    print(f"components mentioning '{sys.argv[3]}': {len(hits)} {' '.join(sorted(set(hits)))[:60]}")
