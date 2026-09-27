# secrets

How Kestrel Freight's services get their secrets and use their keys (fictional company).
Pattern P04.

- `bench.sh` runs OpenBao 2.7.0 in DEVELOPMENT MODE: in memory, unsealed, a fixed root
  token, no TLS. Never production. Production adds: persistent storage, TLS, a sealed
  start with unseal keys held by named people (or auto-unseal), and the root token
  revoked after setup.
- `apply.sh` rebuilds the bench from this folder. Policies live here; secret VALUES are
  generated on the bench and never committed. `.bench/` is ignored by git.
- `policies/` one policy per service or role.
- `bao.hcl` declares the audit device (OpenBao 2 refuses to enable one through its API).
- `audit.py` lists who asked for which secret or key operation and whether they got it.
- `keys.conf` key lifecycle settings. `pii.sh` encrypt / decrypt / rewrap by key name.
- `db-role.env` how long a database credential may live. `creds.sh` asks for one;
  `db.sh` uses it against the stand-in shipments database (MariaDB 10.11, internal network).

## Who holds which key

| key          | lives in     | uses it                  | manages it               | exportable |
|--------------|--------------|--------------------------|--------------------------|------------|
| shipment-pii | OpenBao only | pii-app (Shipment API)   | key-custodian (security) | no         |
|              |              | pii-rewrap: rewrap only  |                          |            |

Checked by `checks/secrets.py`, `checks/keys.py` and `checks/dbcreds.py` against the live bench.
