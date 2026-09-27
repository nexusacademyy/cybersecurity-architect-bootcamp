# platform/

Kestrel's container platform, as a DESIGN TEST BENCH (fictional company).

- `kind/sa-k8s.yaml` - one kind node, Kubernetes pinned, API server on loopback.
- `k.sh` - kubectl for the bench (the node's own kubectl; no kubectl on the host).
- `../checks/platform.py` - what the bench is, measured: FAIL or OPEN.
- `tenants/` - one namespace per team, a deployer account, Role + RoleBinding.
- `probes/` - three test pods: privileged, plain, restricted.
- `can.sh` - one question to the API server; `../checks/tenancy.py` asks them all.
- `flows/` - stand-ins for Shipment API and Dispatch Service; `reach.sh` asks if a flow works.
- `netpol/` - default deny, allow DNS, and the one drawn flow, at both ends.
- `kyverno/` - install (pinned manifest), the disallow-privileged policy, the CLI.

The bench proves decisions: a namespace refuses a pod, a service account is
refused a verb, a flow is dropped. It is not a production cluster: one node,
no high availability, no cloud identity, no managed control plane. See ADR-0015.

Rebuild: `../bin/kind create cluster --config platform/kind/sa-k8s.yaml`
Remove:  `../bin/kind delete cluster --name sa-k8s`

Tenancy: ADR-0016. No tenant account is bound cluster-wide.
Pod security: ADR-0017. Tenants enforce baseline, warn and audit restricted,
and move to restricted after a server dry run of the label shows no violations.
Network: ADR-0018. Tenants deny all traffic by default; each drawn flow is
allowed by both owners and proven with reach.sh.
Admission: ADR-0019. Kyverno refuses privileged pods in every namespace except
kube-system and kyverno; checks/platform.py FAILS if no webhook sends pods to it.
