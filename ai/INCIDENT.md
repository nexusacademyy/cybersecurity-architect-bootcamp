# ai/INCIDENT.md - the support assistant's incident procedure (Kestrel Freight, fictional)

Trigger: the assistant shows a customer something that is not theirs (risk R09),
a tool runs without an allowing decision (`python3 ai/review.py` fails), or the
model file no longer matches `ai/model.lock`.

1. Pull the switch: `sh ai/switch.sh off` (security-team). Every tool call is
   denied by policy; the assistant still answers without tools.
2. Keep the evidence: `ai/.bench/audit.jsonl` and the policy engine's decision
   log. Never clear either before the review is written.
3. Tell: Customer Service Lead (owns R09), Head of Operations.
4. Switch back on only when the cause is known and `ai/review.py` passes.
5. A restart of the policy engine turns the switch back ON (bench: in memory).
   After any restart during an incident, pull it again.

switch owner: security-team
test: monthly - pull the switch, ask one question, read the denial, switch on.
switch last tested: 2026-09-28
