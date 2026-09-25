#!/bin/sh
# ask-change.sh - may the last signed-in user change a delivery address?
# The token from login.py, checked against the realm's PUBLISHED signing keys.
d=$(dirname "$0")
curl -s http://127.0.0.1:8180/realms/kestrel/protocol/openid-connect/certs \
  | jq -Rs '{jwks: .}' > "$d/.bench/keys.json"
jq -Rs '{token: .}' "$d/.bench/last-token.jwt" > "$d/.bench/input.json"
docker run --rm -v "$PWD/$d:/i:ro" openpolicyagent/opa:1.21.0 eval -f pretty \
  -i /i/.bench/input.json -d /i/.bench/keys.json -d /i/stepup.rego 'data.kestrel.stepup.decision'
