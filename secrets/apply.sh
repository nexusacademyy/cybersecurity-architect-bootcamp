#!/bin/sh
# secrets/apply.sh - rebuilds the bench from this repository: policies from secrets/policies/,
# secret VALUES generated here (never in git), transit keys from secrets/keys.conf,
# one short-lived token per service or role.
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
$B secrets list | grep -q '^transit/' || { $B secrets enable transit >/dev/null && echo "transit engine enabled"; }
$B read transit/keys/shipment-pii >/dev/null 2>&1 ||
  { $B write -f transit/keys/shipment-pii >/dev/null && echo "key shipment-pii created inside OpenBao"; }
if [ -f secrets/keys.conf ]; then
  grep -v '^#' secrets/keys.conf | while read -r key settings; do
    [ -n "$key" ] && $B write "transit/keys/$key/config" $settings >/dev/null && echo "key $key: $settings"
  done
fi
for s in shipment-api dispatch pii-app pii-rewrap key-custodian; do
  $B token create -policy="$s" -ttl=1h -display-name="$s" -field=token > "secrets/.bench/$s.token" &&
    echo "token issued: $s, policy $s, one hour"
done
