# authz

Who may do what to which shipment. Filled in Section 9.

- `model.fga` - the authorisation model AS CODE: types, relations, permissions.
- `tuples.yaml` - bench relationships (fictional). In production the
  shipment service writes these; they are data, not code.
- `bench.sh up|down|ps` - OpenFGA in DEVELOPMENT MODE on 127.0.0.1:8280.
  Never production: no datastore, no authentication, no TLS.
- `apply.sh` - replaces the bench store with one built from these files.
- `fga.sh` - the OpenFGA command line, pointed at the bench.
