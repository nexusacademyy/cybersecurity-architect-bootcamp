#!/usr/bin/env python3
"""options.py - score a decision's options WITHOUT inventing numbers.
1. Must-haves are yes/no: one 'no' eliminates the option, with its evidence.
2. Costs are levels (none < low < moderate < high), each with a basis. A quantity in a
   basis (money, a percentage, per year, hours) FAILS: a guess dressed as data.
3. An option DOMINATES another if it is no worse on every cost line and better on one.
   Nothing is weighted or summed. If no survivor dominates the rest, the choice is a
   judgement and the ADR must own it.
4. If the ADR exists, it must list EVERY option (eliminated ones too) and choose the winner."""
import json, os, re, sys
d = json.loads(sys.argv[1])
QTY = re.compile(r"[$€£]\s*\d|\d[\d,.]*\s*(%|k\b|a year|a month|per\b|hours?\b|days?\b|FTE\b)")
L = d["levels"]; LINES = ("build", "run", "people", "exceptions")
fail, alive = 0, []
print(f"decision {d['decision']}: {d['question']}")
for o in d["options"]:
    no = [m for m, v in o["must"].items() if v not in (True, "yes")]
    if no:
        print(f"OUT   {o['name']:<32} fails {' '.join(no)}\n        {o['evidence']}")
        continue
    bad = [f"{k}: '{o['cost'][k]['basis']}' is a quantity, not a level" for k in LINES
           if QTY.search(o["cost"][k]["basis"])]
    bad += [f"{k}: level '{o['cost'][k]['level']}' is not one of {L}" for k in LINES
            if o["cost"][k]["level"] not in L]
    for b in bad:
        print(f"FAIL  {o['name']:<32} {b}")
    fail += len(bad)
    alive.append(o)
if fail:
    print(f"options: {len(d['options'])}   failing: {fail}"); sys.exit(1)
print(f"{'':6}{'':32}" + "".join(f"{k:<12}" for k in LINES))
for o in alive:
    print(f"IN    {o['name']:<32}" + "".join(f"{o['cost'][k]['level']:<12}" for k in LINES))
r = lambda o, k: L.index(o["cost"][k]["level"])
dom = lambda a, b: all(r(a, k) <= r(b, k) for k in LINES) and any(r(a, k) < r(b, k) for k in LINES)
top = [a for a in alive if not any(dom(b, a) for b in alive if b is not a)]
for a in alive:
    for b in alive:
        if a is not b and dom(a, b):
            print(f"      {a['name']} dominates {b['name']}")
win = top[0]["name"] if len(top) == 1 else None
print(f"RESULT  {win} (by dominance)" if win else
      f"RESULT  no option dominates: {', '.join(o['name'] for o in top)} - a judgement the ADR must own")
if os.path.exists(d["adr"]):
    t = open(d["adr"]).read()
    opts = t.split("## Considered Options")[1].split("## ")[0]
    for o in d["options"]:
        if o["name"] not in opts:
            fail += 1; print(f"FAIL  {d['adr']} does not list '{o['name']}'")
    m = re.search(r'Chosen option: "([^"]+)"', t)
    if win and (not m or m[1] != win):
        fail += 1; print(f"FAIL  {d['adr']} does not choose '{win}'")
    print(f"{'OK  ' if not fail else 'FAIL'}  {d['adr']}   failing: {fail}")
sys.exit(1 if fail else 0)
