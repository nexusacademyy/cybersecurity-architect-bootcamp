#!/usr/bin/env python3
"""show.py zones|conduits - ot/model.yaml as a table (yq, no network)."""
import json, subprocess, sys
y = subprocess.run(["docker", "run", "--rm", "-i", "--network", "none", "mikefarah/yq:4.53.6",
                    "-o=json", "."], stdin=open("ot/model.yaml"), capture_output=True, check=True)
m = json.loads(y.stdout)
if sys.argv[1:] == ["zones"]:
    print(f"{'zone':<14}{'kind':<12}{'SL-T':<6}{'SL-A':<6}{'owner':<23}gap until")
    for i, z in m["zones"].items():
        g = z.get("gap", {}).get("until", "-")
        print(f"{i:<14}{z['kind']:<12}{z['sl_target']:<6}{z['sl_achieved']:<6}{z['owner']:<23}{g}")
else:
    print(f"{'id':<5}{'from -> to':<30}{'opened by':<14}{'logged':<8}carries")
    for c in m["conduits"]:
        print(f"{c['id']:<5}{c['from'] + ' -> ' + c['to']:<30}{c['opened_by']:<14}"
              f"{'yes' if c.get('logged') else 'NO':<8}{c['carries']}")
    print(f"model {m['model']}   zones: {len(m['zones'])}   conduits: {len(m['conduits'])}")
