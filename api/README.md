# api/

Kestrel's API contracts (fictional company). Filled in Section 14.

- `STANDARD.md` - Kestrel's API standard: five rules, each with a reason.
- `shipment-api.yaml` - the Shipment API contract, OpenAPI 3.1.
- `../policy/api/standard.rego` - the standard as policy; `standard_test.rego` its tests.
- `../checks/api.sh` - every contract in this folder against the standard, and the
  policy's tests under BOTH engines (ADR-0002).

Decision: ADR-0022. A contract that breaks the standard fails the check before
review, not after deployment.
