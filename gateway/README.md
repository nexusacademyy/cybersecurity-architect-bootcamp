# gateway/

Kestrel's API gateway, as a DESIGN TEST BENCH (fictional company). Filled in Section 14.

- `envoy.yaml` - Envoy 1.39.1. Every external call to the Shipment API passes here.
  The JWT filter checks signature, issuer and audience against the realm's published keys.
- `service.py` - STAND-IN Shipment API. Prints one line for every request it receives.
- `bench.sh up|down|ps` - gateway on 127.0.0.1:9580; the service on an internal network only.
  Needs `identity/bench.sh up` and `identity/apply.sh` first (the realm's keys).
- `call.sh TOKEN METHOD PATH` - one request as a client sends it.
- `../checks/gateway.py` - asks the live gateway: FAIL or OK, per rule.

Decision: ADR-0020. The service never sees a request without a valid realm token
(except /health), never sees the token itself, and takes identity only from the
headers the gateway writes from the token's claims.

Open (said on air, Section 14)
- development mode: plain http on loopback, Keycloak start-dev. Production adds TLS
  at the gateway, a fixed issuer name, and more than one gateway instance.
- the gateway decides WHO; which shipment a caller may see is still asked of
  policy/ and authz/, not here.
