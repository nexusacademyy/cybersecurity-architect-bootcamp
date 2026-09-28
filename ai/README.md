# ai

Kestrel Freight's planned customer support assistant (fictional company), as a bench.
**A bench, not production:** one small local model, one gateway, run on one machine.
It proves design decisions; it is not the assistant Kestrel would ship.

- `model.lock` - the one model file and server image this design allows, pinned by hash.
- `bench.sh` - the model on an internal network with no route out; the gateway in front.
- `gateway.py` - the only way to the model: a key per caller, a cap on tokens per call.
- `ask.sh`, `show.py` - one call through the gateway, printed short.
- Checked by `checks/ai.py` (ADR-0033).
