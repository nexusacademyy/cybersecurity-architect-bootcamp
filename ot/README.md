# ot

One Kestrel Freight depot's sorting line as zones and conduits. Kestrel Freight is fictional.
**A model, not a plant:** nothing in this folder talks to a controller, and the model being
right does not make a depot right. Each depot's own risk assessment checks the plant against it.

| File | What it is |
|---|---|
| `model.yaml` | zones (kind, target and achieved security level, owner, gap) and conduits (ends, who opens it, logged, owner, who can isolate it, what it carries) |
| `show.py` | `python3 ot/show.py zones` / `conduits` - the model as a table |

Words from ISA/IEC 62443: zone, conduit, SL-T (target), SL-A (achieved). The rules are
Kestrel's own, in `policy/ot/zones.rego` (OT01-OT07), each naming the published principle it
serves. Checked by `checks/ot.sh`: the model with Conftest, then the rules' tests under both
engines (ADR-0002).

Open: the line's controllers achieve SL 1 against a target of 2 - an owned gap until
2026-12-31. Re-routes wait for the next sort plan pull (ADR-0032). The safety system has no
conduit, and nothing here models it beyond its zone.
