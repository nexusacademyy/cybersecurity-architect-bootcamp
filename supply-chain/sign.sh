#!/bin/sh
# sign.sh <name> - sign the RECORDED DIGEST (never a tag) with the bench key.
cd "$(dirname "$0")/.."
ref=$(grep "^$1|" supply-chain/digests.conf | cut -d'|' -f2)
sh supply-chain/cosign.sh sign --key supply-chain/.keys/cosign.key \
  --signing-config supply-chain/signing-config.json -y "$ref"
