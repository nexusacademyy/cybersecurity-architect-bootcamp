---
status: accepted
date: 2026-09-28
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Customer Service Lead, platform-team (fictional)
informed: Head of Operations (fictional)
---

# The new customer platform: a backend for frontend replaces the portal

## Context and Problem Statement

The portal is a browser-based client: access tokens live in the browser
(recorded in Section 14 as the weakest of the browser patterns). The capstone
platform replaces the portal. Where do tokens live, and what does the browser hold?

## Considered Options

* Keep the browser-based client with shorter tokens - out: tokens still reach page scripts
* Token-mediating backend - out: tokens still handed to the browser to call APIs
* Backend for frontend: the browser holds a session cookie, the BFF holds the tokens

## Decision Outcome

Chosen option: "Backend for frontend", because no token ever reaches the browser.
The BFF calls the Shipment API only through the API Gateway, and asks the support
assistant with the customer's session as its key. Every crossing is in
model/workspace.dsl and passes checks/boundaries.py.

### Consequences

* Good, because a page script can no longer read a token.
* Bad, because the BFF holds sessions: it must be as available as the portal was (A1).
