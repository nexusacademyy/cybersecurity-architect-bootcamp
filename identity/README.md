# identity

How Kestrel's users sign in. Filled in Section 9.

- `realm.json` - the bench realm AS CODE: settings, the customer-portal client, its flows.
- `user-profile.json` - which user attributes exist and who may write them.
- `users.py` - the bench users; their secrets are made once and kept in `.bench/`.
- `bench.sh up|down|ps` - Keycloak in DEVELOPMENT MODE on 127.0.0.1:8180. Never production.
- `apply.sh` - deletes the bench realm and rebuilds it from these files.
- `kc.sh` - the admin command line inside the container.
- `login.py USER` - signs in as the portal would: code flow with PKCE.
- `stepup.rego`, `ask-change.sh` - the address-change rule: gold, under five minutes.

Open (said on air, Section 9)
- gold = password + one-time code. NOT phishing-resistant (NIST SP 800-63B-4).
  Staff and admin sign-in need passkeys (WebAuthn), designed in this section.
- policy/ (the zero trust bench) still trusts its own test key, not this realm.
- development mode only: production runs `start` with TLS, a real database
  and a fixed hostname.
