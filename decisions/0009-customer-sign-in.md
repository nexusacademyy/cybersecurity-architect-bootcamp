---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team (fictional)
informed: customer service, partner management (fictional)
---

# Customers sign in through one OpenID provider, code flow with PKCE

## Context and Problem Statement

Control C01 says customers log in with OpenID Connect. Which provider,
which flow for the portal, and what may the token the API receives say?

## Decision Drivers

* RFC 9700: public clients MUST use PKCE; no password grant; exact
  redirect URIs; audience-restricted, least-privilege access tokens.
* The API needs the customer's organisation (A4) and nothing personal.
* The realm is code in this repository and a check reads the live one.

## Considered Options

* Keycloak realm, portal as a public client, code flow with PKCE
* A portal backend holding a confidential client for the browser
* The password grant, the portal posting the password itself

## Decision Outcome

Chosen option: "Keycloak realm, portal as a public client, code flow
with PKCE", because it meets every RFC 9700 rule above with the portal
as it is today. The password grant is excluded by RFC 9700 section 2.4.

### Consequences

* Good, because tokens name one audience and carry only `org`.
* Bad, because the access token lives in the browser; a portal backend
  is the stronger option and is revisited when the portal changes.

### Confirmation

`python3 checks/identity.py` passes against the running realm.

## More Information

Bench: [identity/README.md](../identity/README.md). The zero trust
bench (ADR-0008) still trusts its own test key, not this realm.
