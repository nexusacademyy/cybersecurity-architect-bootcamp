# policy

Rego policies and their tests. Filled from Section 8.

- `zt/` - the access policy the PEP enforces (package `kestrel.authz`) and its data.
- `cloud/` - the cloud organisation's layout rules (package `kestrel.cloud`) and tests.
- `iac/` - Kestrel's organisation rules for OpenTofu source (package
  `kestrel.iac`, IAC01-IAC04) and for the offline PLAN (package
  `kestrel.plan`, PLAN01-PLAN03), with tests; run by `checks/iac.sh`.
- `pep/` - Envoy, the policy enforcement point, and a STAND-IN for the Shipment API.
- `pdp/` - OPA with its Envoy plugin, the policy decision point.
- `bench.sh up|down|ps` - runs all three on this machine. Only the PEP publishes a port.
- `keys.sh` - fresh TEST keys at every start, in `.bench/`, which is never committed.
- `ask.sh WHO METHOD PATH [DEVICE]` - one request through the PEP.
