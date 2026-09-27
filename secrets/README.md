# secrets

How Kestrel Freight's services get their secrets (fictional company). Pattern P04.

- `bench.sh` runs OpenBao 2.7.0 in DEVELOPMENT MODE: in memory, unsealed, a fixed root
  token, no TLS. Never production. Production adds: persistent storage, TLS, a sealed
  start with unseal keys held by named people (or auto-unseal), and the root token
  revoked after setup.
- `apply.sh` rebuilds the bench from this folder. Policies live here; secret VALUES are
  generated on the bench and never committed. `.bench/` is ignored by git.
- `policies/` one policy per service: read its own path, nothing else, never write.
- `bao.hcl` declares the audit device (OpenBao 2 refuses to enable one through its API).
- `audit.py` lists who asked for which secret and whether they got it.

Checked by `checks/secrets.py` against the live bench.
