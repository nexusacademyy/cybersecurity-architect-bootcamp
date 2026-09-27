#!/bin/sh
# verify.sh <name> [tag] - verify with the committed public key. Default: the recorded digest.
# With "tag": whatever the registry's release tag points at NOW.
cd "$(dirname "$0")/.."
line=$(grep "^$1|" supply-chain/images.conf); tag=$(echo "$line" | cut -d'|' -f3)
ref=$(grep "^$1|" supply-chain/digests.conf | cut -d'|' -f2)
[ "$2" = tag ] && ref="$(echo "$line" | cut -d'|' -f4):${tag#*:}"
echo "verifying $(echo "$ref" | cut -c1-63)..."
sh supply-chain/cosign.sh verify --key supply-chain/cosign.pub --insecure-ignore-tlog=true "$ref" \
  > supply-chain/out/verify.txt
rc=$?
grep -E '^  - |^Error|^error|no signatures|no matching' supply-chain/out/verify.txt | cut -c1-100
echo "verify exit code: $rc"
exit $rc
