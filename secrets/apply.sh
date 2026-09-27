#!/bin/sh
# secrets/apply.sh - rebuilds the bench from this repository: policies from secrets/policies/,
# secret VALUES generated here (never in git), one short-lived token per service.
cd "$(dirname "$0")/.." || exit 1
B="sh secrets/bao.sh admin"
mkdir -p secrets/.bench
for p in secrets/policies/*.hcl; do
  n=$(basename "$p" .hcl)
  $B policy write "$n" "/bench/policies/$n.hcl" >/dev/null && echo "policy $n written"
done
for s in shipment-api dispatch; do
  $B kv get "secret/$s/db" >/dev/null 2>&1 && continue
  v=$(head -c 18 /dev/urandom | base64 | tr -d '/+=')
  $B kv put "secret/$s/db" username="$(echo $s | tr - _)" password="$v" >/dev/null &&
    echo "secret secret/$s/db written, value generated on the bench"
done
for s in shipment-api dispatch; do
  $B token create -policy="$s" -ttl=1h -display-name="$s" -field=token > "secrets/.bench/$s.token" &&
    echo "token issued: $s, policy $s, one hour"
done
