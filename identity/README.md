# identity

How Kestrel's users sign in. Filled in Section 9.

- `realm.json` - the bench realm AS CODE: settings, the customer-portal client, its flows.
- `user-profile.json` - which user attributes exist and who may write them.
- `users.py` - the bench users; their secrets are made once and kept in `.bench/`.
- `bench.sh up|down|ps` - Keycloak in DEVELOPMENT MODE on 127.0.0.1:8180. Never production.
- `apply.sh` - deletes the bench realm and rebuilds it from these files.
- `kc.sh` - the admin command line inside the container.
