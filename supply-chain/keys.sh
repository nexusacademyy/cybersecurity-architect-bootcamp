#!/bin/sh
# keys.sh - the bench signing key pair. Private key + its password -> supply-chain/.keys/ (git-ignored,
# never committed). Public key -> supply-chain/cosign.pub (committed: it is what a verifier trusts).
# Production: the private key lives in a KMS (cosign accepts a KMS key reference) or signing is keyless.
cd "$(dirname "$0")/.."
[ -f supply-chain/.keys/cosign.key ] && { echo "key pair exists - not overwritten"; exit 0; }
mkdir -p supply-chain/.keys
head -c 18 /dev/urandom | base64 > supply-chain/.keys/password
sh supply-chain/cosign.sh generate-key-pair --output-key-prefix supply-chain/.keys/cosign
mv supply-chain/.keys/cosign.pub supply-chain/cosign.pub && echo "public key: supply-chain/cosign.pub"
