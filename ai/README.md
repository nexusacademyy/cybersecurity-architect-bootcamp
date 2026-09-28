# ai

Kestrel Freight's planned customer support assistant (fictional company), as a bench.
**A bench, not production:** one small local model, one gateway, run on one machine.
It proves design decisions; it is not the assistant Kestrel would ship.

- `model.lock` - the one model file and server image this design allows, pinned by hash.
- `bench.sh` - the model on an internal network with no route out; the gateway in front.
- `gateway.py` - the only way to the model: a key per caller, a cap on tokens per call.
- `ask.sh`, `show.py` - one call through the gateway, printed short.
- Checked by `checks/ai.py` (ADR-0033).
- `policy/` - what the assistant's tools may do, decided by OPA, default deny (ADR-0034).
  `shipments.json` is fictional bench data. Checked by `checks/aitools.sh`, both engines.
- `review.py`, `decision.py` - every tool call joined to OPA's own decision (ADR-0035).
  The gateway logs a hash of the question, never its text, and masks new addresses.
- `switch.sh off|on` - the tools switch (ADR-0040): off = every tool call denied by policy.
  `INCIDENT.md` - when to pull it, who is told, the last test; checked by AI08.
