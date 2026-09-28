#!/usr/bin/env python3
"""import.py - the SP 800-53 Rev.5 5.2.0 informative references out of NIST's CSF 2.0 Reference Tool
export (data/refs-2.0.xlsx, standard library only) into sp800-53-5.2.0.csv, which we commit.
Keeps only lines for the release our matrix names; drops every other source, SCF included (its
licence forbids derived mappings - see research FACTS)."""
import collections, csv, os, re, zipfile, xml.etree.ElementTree as ET
os.chdir(os.path.dirname(os.path.abspath(__file__)))
M = "{http://schemas.openxmlformats.org/spreadsheetml/2006/main}"
z = zipfile.ZipFile("data/refs-2.0.xlsx")
ss = ["".join(t.text or "" for t in si.iter(M + "t")) for si in ET.fromstring(z.read("xl/sharedStrings.xml")).iter(M + "si")]
def cell(c):
    v = c.find(M + "v")
    return "" if v is None else ss[int(v.text)] if c.get("t") == "s" else v.text
KEEP = "SP 800-53 Rev 5.2.0: "
rows, subs, drop, fam, gone = set(), set(), collections.Counter(), {}, set()
for r in ET.fromstring(z.read("xl/worksheets/sheet2.xml")).iter(M + "row"):
    cs = {re.sub(r"\d", "", c.get("r")): cell(c) for c in r.findall(M + "c")}
    m = re.match(r"([A-Z]{2}\.[A-Z]{2}-\d\d): ", cs.get("C", ""))
    if not m:
        continue
    subs.add(m[1])
    if "withdrawn" in cs["C"].lower():
        gone.add(m[1]); continue
    for ref in filter(None, cs.get("E", "").split("\n")):
        if ref.startswith(KEEP):
            x = re.fullmatch(r"([A-Z]{2})-(\d+)(?:\((\d+)\))?", ref[len(KEEP):].strip())
            if not x:                        # a whole family ("CP"), not a control
                fam[m[1]] = ref[len(KEEP):].strip(); continue
            f, n, e = x.groups()
            rows.add((m[1], f"{f}-{int(n)}" + (f"({int(e)})" if e else "")))
        else:
            drop[ref.split(":")[0]] += 1
with open("sp800-53-5.2.0.csv", "w", newline="") as fh:
    w = csv.writer(fh, lineterminator="\n"); w.writerow(["csf_subcategory", "sp800_53"])
    w.writerows(sorted(rows))
print(f"subcategories: {len(subs) - len(gone)} live, {len(gone)} withdrawn   SP 800-53 Rev.5 5.2.0 references kept: {len(rows)}")
print(f"family-only references skipped: {len(fam)}  ({' '.join(f'{k}={v}' for k, v in sorted(fam.items()))})")
print(f"other sources dropped: {sum(drop.values())} lines from {len(drop)} sources, SCF: {drop['SCF']} lines")
print(f"wrote sp800-53-5.2.0.csv  ({len({r[1] for r in rows})} distinct SP 800-53 ids)")
