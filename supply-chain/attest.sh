#!/bin/sh
# attest.sh <name> [verify] - attach the committed SBOM to the recorded digest as a SIGNED
# CycloneDX attestation, or verify that attestation and read what it says.
cd "$(dirname "$0")/.."
ref=$(grep "^$1|" supply-chain/digests.conf | cut -d'|' -f2)
if [ "$2" != verify ]; then
  sh supply-chain/cosign.sh attest --key supply-chain/.keys/cosign.key --type cyclonedx \
    --signing-config supply-chain/signing-config.json -y \
    --predicate "supply-chain/sbom/$1.cdx.json" "$ref"
  exit $?
fi
sh supply-chain/cosign.sh verify-attestation --key supply-chain/cosign.pub --type cyclonedx \
  --insecure-ignore-tlog=true "$ref" > supply-chain/out/attest.txt
rc=$?
grep -E '^  - ' supply-chain/out/attest.txt
grep '^{' supply-chain/out/attest.txt | head -1 | jq -r .payload | base64 -d | jq -r \
  '"predicate: \(.predicateType)", "SBOM describes: \(.predicate.metadata.component.version[:19])"'
echo "verify-attestation exit code: $rc"
exit $rc
