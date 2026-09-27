# Kestrel API standard (fictional) - checked by policy/api/standard.rego

Every API contract...
API-01 drops authentication only with an x-kestrel-public reason (API2:2023)
API-02 accepts only tokens from the realm: openIdConnect (ADR-0009, ADR-0020)
API-03 lists only https servers (tokens and data in transit, STRIDE I)
API-04 documents the refusals the gateway sends: 401, 403, 413, 429 (ADR-0021)
API-05 gives every string a client sends a maxLength (API4:2023)
