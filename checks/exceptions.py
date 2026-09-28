#!/usr/bin/env python3
"""exceptions.py - Kestrel's exception register (exceptions/register.yaml) against the six
files that hold suppressions (the sixth: control gaps in controls/register.yaml) and against today's date. FAIL: a suppression with no entry,
an entry with no suppression, a missing field, a team where a role belongs, an acceptor who
owns no risk in risk/register.yaml or who proposed it, an expiry the source does not share.
EXPIRED: past its date - a renewal is a new decision, not an edited date."""
import datetime, json, re, sys
reg, dec, gry, cov, ot, risk, ctl = (json.loads(a) for a in sys.argv[1:8])
args = sys.argv[8:]
today = datetime.date.fromisoformat(args[args.index("--today") + 1]) if "--today" in args \
    else datetime.date.today()
found = {}                                            # source ref -> (who, expiry)
for x in dec["decisions"]:
    found[f"scanners/decisions.yaml#{x['id']}"] = (x["owner"], str(x["expires"]))
for x in gry.get("ignore", []):
    m = re.search(r"owner=(\S+) review-by=(\S+)", x["reason"])
    found[f"supply-chain/grype.yaml#{x['vulnerability']}"] = (m[1], m[2])
for x in cov.get("gaps", []):
    found[f"coverage/map.yaml#{x['id']}"] = (x["owner"], str(x["expires"]))
for z, v in ot["zones"].items():
    if v.get("gap"):
        found[f"ot/model.yaml#{z}"] = (v["gap"]["owner"], str(v["gap"]["until"]))
for x in ctl["controls"]:
    if x.get("gap"):
        found[f"controls/register.yaml#{x['id']}"] = (x["gap"]["owner"], str(x["gap"]["until"]))
owners = {r["owner"] for r in risk["risks"]}
for r in risk["risks"]:
    if r.get("response") == "accept":
        found[f"risk/register.yaml#{r['id']}"] = (r["approved_by"], str(r["accepted_until"]))
if args[:1] == ["find"]:
    for s, (who, exp) in found.items():
        print(f"{s:<40} {who:<24} {exp}")
    names = sorted({w for w, _ in found.values()})
    print(f"found {len(found)} exceptions in {len({s.split('#')[0] for s in found})} files; "
          f"named owners: {len(names)}")
    sys.exit(0)
ents = reg.get("exceptions") or []
if args[:1] == ["show"]:
    for e in ents:
        if e["id"] == args[1]:
            for k, v in e.items():
                print(f"{k + ':':<14}{v}")
    sys.exit(0)
NEED = ("id", "source", "what", "owner", "accepted_by", "proposed_by", "compensating",
        "expires", "reopen_if")
bad, expired, seen = 0, [], set()
def fail(i, msg):
    global bad
    bad += 1
    print(f"FAIL     {i:<5} {msg}"[:98])
for e in ents:
    i = e.get("id", "?")
    miss = [k for k in NEED if not e.get(k)]
    if miss:
        fail(i, f"missing {', '.join(miss)}"); continue
    seen.add(e["source"])
    exp = str(e["expires"])
    if e["source"] not in found:
        fail(i, f"{e['source']} holds no such suppression")
    elif found[e["source"]][1] != exp:
        fail(i, f"expires {exp}, but {e['source'].split('#')[0]} says {found[e['source']][1]}")
    if e["owner"].endswith("-team"):
        fail(i, f"owner '{e['owner']}' is a team, not a named role")
    if e["accepted_by"] not in owners:
        fail(i, f"accepted by '{e['accepted_by']}', who owns no risk in risk/register.yaml")
    if e["accepted_by"] == e["proposed_by"]:
        fail(i, f"accepted by its own proposer, '{e['proposed_by']}'")
    if datetime.date.fromisoformat(exp) < today:
        expired.append(i)
        print(f"EXPIRED  {i:<5} {exp}  {e['what']}"[:98])
for s in found:
    if s not in seen:
        fail("-", f"NOT IN REGISTER  {s}")
live = [str(e["expires"]) for e in ents if e.get("expires") and e["id"] not in expired]
nxt = min(live) if live else "-"
print(f"register {today}: {len(ents)} entries, {len(found)} suppressions found   failing: {bad}"
      f"   expired: {len(expired)}")
print(f"next expiry: {nxt} ({live.count(nxt)} entries)" if live else "next expiry: none")
print("OK  every exception is owned, accepted and dated" if not bad and not expired
      else "FAIL exception register")
sys.exit(1 if bad or expired else 0)
