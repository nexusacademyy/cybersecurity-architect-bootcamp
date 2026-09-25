#!/bin/sh
# keys.sh - fresh TEST keys for this bench, made at every start, never committed
# (.bench/ is git-ignored). Section 9 replaces the token key with an identity
# provider; production device certificates come from the phone management system.
B=$(cd "$(dirname "$0")" && pwd)/.bench
rm -rf "$B"; mkdir -p "$B/pki" && cd "$B" || exit 1
openssl rand -hex 32 > key
printf '{"idp": {"issuer": "kestrel-bench", "test_key": "%s"}}\n' "$(cat key)" > idp.json
cd pki
q() { openssl "$@" 2>/dev/null; }
q req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 30 \
  -subj "/CN=Kestrel bench device CA" -keyout ca.key -out ca.crt
cert() {  # name subject-alt-name
  q req -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -subj "/CN=$1" \
    -keyout "$1.key" -out "$1.csr"
  printf 'subjectAltName=%s\n' "$2" > "$1.ext"
  q x509 -req -in "$1.csr" -CA ca.crt -CAkey ca.key -CAcreateserial -days 30 \
    -extfile "$1.ext" -out "$1.crt"
}
cert pep "DNS:localhost,IP:127.0.0.1"
cert phone-17 "URI:urn:kestrel:device:phone-17"
cert phone-23 "URI:urn:kestrel:device:phone-23"
chmod 644 *.key; rm -f *.csr *.ext *.srl
