---
id: P04
name: Vault
status: in-use
problem: Secrets end up in config files and images.
solution: One secrets store; services fetch secrets under a policy.
where: []
controls: []
decisions: [0023-secrets-in-openbao.md, 0024-transit-encryption.md, 0025-dynamic-database-credentials.md]
---

# P04 Vault

See `README.md` for the fields. Our own wording. Built in `secrets/`
(OpenBao, development mode on the bench).
