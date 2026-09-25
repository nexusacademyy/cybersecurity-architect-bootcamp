# authz

Who may do what to which shipment. Filled in Section 9.

- `model.fga` - the authorisation model AS CODE: types, relations, permissions.
- `tuples.yaml` - bench relationships (fictional). In production the
  shipment service writes these; they are data, not code.
- `bench.sh up|down|ps` - OpenFGA in DEVELOPMENT MODE on 127.0.0.1:8280.
  Never production: no datastore, no authentication, no TLS.
- `apply.sh` - replaces the bench store with one built from these files.
- `fga.sh` - the OpenFGA command line, pointed at the bench.
- `model.fga.yaml` - the model's tests: Kestrel's access rules as assertions.
  `sh authz/fga.sh model test --tests model.fga.yaml` needs no server.

Open (said on air, Section 9)
- The shipment API does not ask this store yet: sa-shipment-api (Section 8)
  still decides with policy/. Wiring the PEP to OpenFGA is later work.
- A carrier keeps access until its tuple is deleted; nothing ends it at delivery.
- development mode only: production adds a datastore, authentication and TLS.
