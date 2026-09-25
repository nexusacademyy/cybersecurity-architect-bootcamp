# platform/

Kestrel's container platform, as a DESIGN TEST BENCH (fictional company).

- `kind/sa-k8s.yaml` - one kind node, Kubernetes pinned, API server on loopback.
- `k.sh` - kubectl for the bench (the node's own kubectl; no kubectl on the host).
- `../checks/platform.py` - what the bench is, measured: FAIL or OPEN.
- `tenants/` - one namespace per team, a deployer account, Role + RoleBinding.
- `probes/` - three test pods: privileged, plain, restricted.
- `can.sh` - one question to the API server; `../checks/tenancy.py` asks them all.

The bench proves decisions: a namespace refuses a pod, a service account is
refused a verb, a flow is dropped. It is not a production cluster: one node,
no high availability, no cloud identity, no managed control plane. See ADR-0015.

Rebuild: `../bin/kind create cluster --config platform/kind/sa-k8s.yaml`
Remove:  `../bin/kind delete cluster --name sa-k8s`

Tenancy: ADR-0016. No tenant account is bound cluster-wide.
Pod security: ADR-0017. Tenants enforce baseline, warn and audit restricted,
and move to restricted after a server dry run of the label shows no violations.
