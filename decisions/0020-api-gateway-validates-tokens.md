---
status: accepted
date: 2026-09-27
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Shipment API team, identity team (fictional)
informed: partner managers, platform team (fictional)
---

# External API calls pass a gateway that validates realm tokens first

## Context and Problem Statement

The Shipment API is Internet-facing. Each service checking tokens itself
means each one can get it wrong, and the zero trust bench (ADR-0008) still
trusts its own test key. Where is a token checked, and against what?

## Decision Drivers

* A request without a valid token must never reach a service (OWASP API2:2023).
* One place holds the issuer, the audience and the key source.
* Identity reaches the service only from the token, never from the client.

## Considered Options

* Envoy gateway, JWT filter against the realm's published keys (JWKS)
* Every service validates tokens with its own library
* Gateway forwards the token unchecked; services validate

## Decision Outcome

Chosen option: "Envoy gateway, JWT filter against the realm's JWKS".
`gateway/envoy.yaml`: issuer the kestrel realm, audience `shipment-api`,
keys fetched from the realm and cached 300 s, token NOT forwarded, `sub` and
`org` written to headers, the same headers removed from every incoming request.
Only `/health` is public. `checks/gateway.py` asks the live gateway.

### Consequences

* Good, because an ID token, an altered token and the old test key are refused
  before the service sees them.
* Good, because the service never holds a customer's token.
* Bad, because the gateway is now on every request's path: it needs the API's
  availability target (A1) and more than one instance.
* Bad, because services behind it must refuse traffic that does not come from
  it - on the bench, an internal network; in production, mutual TLS (ADR-0011).
