#!/bin/sh
# cosign.sh <args> - the pinned cosign with the repository mounted. The bench uses NO public
# transparency log and NO public trust root, so cosign's note that it could not fetch one is dropped.
cd "$(dirname "$0")/.."
export COSIGN_PASSWORD="$(cat supply-chain/.keys/password 2>/dev/null)"
out=$(docker run --rm --network host -u "$(id -u)" -e COSIGN_PASSWORD -v "$PWD:/r" -w /r \
  ghcr.io/sigstore/cosign/cosign:v3.1.3 "$@" 2>&1)
rc=$?
printf '%s\n' "$out" | grep -v 'Could not fetch trusted_root.json'
exit $rc
