# gateway/

Kestrel's API gateway, as a DESIGN TEST BENCH (fictional company). Filled in Section 14.

- `envoy.yaml` - Envoy 1.39.1. Every external call to the Shipment API passes here.
  The JWT filter checks signature, issuer and audience against the realm's published keys.
- `service.py` - STAND-IN Shipment API. Prints one line for every request it receives.
- `bench.sh up|down|ps` - gateway on 127.0.0.1:9580; the service on an internal network only.
  Needs `identity/bench.sh up` and `identity/apply.sh` first (the realm's keys).
- `call.sh TOKEN METHOD PATH` - one request as a client sends it.
- `body.sh BYTES`, `burst.sh N PATH` - a booking of a given size; N quick tracking calls.
- `../checks/gateway.py` - asks the live gateway: FAIL or OK, per rule.

Decision: ADR-0020. The service never sees a request without a valid realm token
(except /health), never sees the token itself, and takes identity only from the
headers the gateway writes from the token's claims.

Limits: ADR-0021. No request body over 8 KiB (checked first, before the token);
tracking (/shipments) 5 requests per 60 s, one bucket for this gateway instance,
checked after the token. Refusals: 413 and 429, with x-ratelimit headers.

Open (said on air, Section 14)
- development mode: plain http on loopback, Keycloak start-dev. Production adds TLS
  at the gateway, a fixed issuer name, and more than one gateway instance.
- the tracking bucket is shared by every customer on this instance, and each
  instance has its own. Per-customer limits need a descriptor per org or a global
  rate limit service: not built.
- the gateway decides WHO; which shipment a caller may see is still asked of
  policy/ and authz/, not here.
