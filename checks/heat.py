#!/usr/bin/env python3
"""heat.py - builds risk/heat-table.md (called by checks/heat.sh).
The levels are an ORDER: we compare positions, we never multiply labels.
Outside appetite = likelihood above what the board carries at that impact.
FAIL: an accepted risk outside appetite (only the board can carry it),
      or --check finds risk/heat-table.md stale."""
import difflib, json, sys
reg, app = json.loads(sys.argv[1]), json.loads(sys.argv[2])
L = ["very-low", "low", "moderate", "high", "very-high"]
out = lambda r: L.index(r["likelihood"]) > L.index(app["carry_up_to"][r["impact"]])
rows = [f"Kestrel Freight (fictional) - risk heat table, GENERATED - do not edit.",
        f"From risk/register.yaml {reg['register']} and risk/appetite.yaml {app['appetite']}.",
        "! = outside the board's appetite", "",
        "| impact \\ likelihood | " + " | ".join(f"{x:<9}" for x in L) + " |",
        "|---------------------|" + "|".join("-" * 11 for _ in L) + "|"]
for imp in reversed(L):
    cells = []
    for lk in L:
        ids = [r["id"] for r in reg["risks"] if r["likelihood"] == lk and r["impact"] == imp]
        mark = "!" if L.index(lk) > L.index(app["carry_up_to"][imp]) else ""
        cells.append(f"{' '.join([mark] * bool(mark) + ids):<9}")
    rows.append(f"| {imp:<19} | " + " | ".join(cells) + " |")
rows += ["", "Outside appetite - treated, never accepted by us:"]
rows += [f"  {r['id']}  {r['likelihood'] + ' x ' + r['impact']:<20} {r['response']:<8} "
         + " ".join(r.get("controls") or ["planned: " + r.get("planned", "-")]) for r in reg["risks"] if out(r)]
table = "\n".join(rows) + "\n"
fail = 0
for r in reg["risks"]:
    if r["response"] == "accept" and out(r):
        print(f"FAIL  {r['id']}  accepted, but {r['likelihood']} x {r['impact']} is outside appetite"
              " - only the board can carry it"); fail += 1
n = sum(map(out, reg["risks"]))
if "--write" in sys.argv:
    open("risk/heat-table.md", "w").write(table)
    print(f"wrote risk/heat-table.md   risks: {len(reg['risks'])}   outside appetite: {n}   failing: {fail}")
elif "--check" in sys.argv:
    old = open("risk/heat-table.md").read() if __import__("os").path.exists("risk/heat-table.md") else ""
    if old != table:
        print("FAIL  risk/heat-table.md is stale - run: sh checks/heat.sh --write"); fail += 1
        for d in difflib.unified_diff(old.splitlines(), table.splitlines(), lineterm="", n=0):
            if d[:1] in "+-" and d[:3] not in ("+++", "---"):
                print("   " + d)
    else:
        print(f"OK    risk/heat-table.md matches the register   outside appetite: {n}   failing: {fail}")
else:
    print(table, end="")
    print(f"risks: {len(reg['risks'])}   outside appetite: {n}   failing: {fail}")
sys.exit(1 if fail else 0)
