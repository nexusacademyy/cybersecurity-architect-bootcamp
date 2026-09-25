# network/ - zones and conduits, proven by knocking

Kestrel Freight is fictional. This folder is the NETWORK tier of the design:
which service may open a connection to which, across a zone boundary.

- `segments.json` - the networks (zones and conduits) and which service sits on which.
- `apply.py up|down|ps` - builds the bench from it. Every service is a STAND-IN
  (`standin.py`, answers with its own name). Development bench, this machine only.
- `knock.sh FROM TO` - one connection attempt, from inside FROM's container.
- `call.py URL` - one request from inside a bench container (proxy and certificates optional).
- `../checks/segments.py` - every crossing the model draws must connect; every other
  crossing must not. The model (`model/workspace.dsl`) is the design; the knock is the proof.

A zone is a trust boundary, not a flow rule: inside one zone every service can still
reach every other. That is the identity tier's job (mutual TLS), not this folder's.
On the platform the same table becomes network policies; here it is Docker networks.

## Open (said on air, Section 10)

- A conduit is two-way: the reverse of a drawn call is reported OPEN, not blocked.
- Inside the internal zone every service can reach the database.
- Internet-facing ingress is not on this bench; it is the platform's load balancer.
