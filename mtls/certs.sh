#!/bin/sh
# certs.sh - a BENCH certificate authority for Kestrel's workloads (fictional) and
# one certificate per workload, valid for one day. The identity is a SPIFFE ID in
# the certificate's URI name, one trust domain: spiffe://kestrel.example.
# Production issues these to ATTESTED workloads and rotates them automatically
# (for example SPIRE). Nobody makes them by hand, as this bench script does.
set -e
D="$(cd "$(dirname "$0")" && pwd)/.bench"
rm -rf "$D"; mkdir -p "$D"; cd "$D"
ca() {
  openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 1 \
    -subj "/CN=$2" -keyout "$1.key" -out "$1.crt" 2>/dev/null
}
leaf() {
  openssl req -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -subj "/CN=$1" \
    -keyout "$1.key" -out "$1.csr" 2>/dev/null
  printf 'subjectAltName=URI:%s,DNS:%s\nextendedKeyUsage=serverAuth,clientAuth\n' "$3" "$4" > "$1.ext"
  openssl x509 -req -in "$1.csr" -CA "$2.crt" -CAkey "$2.key" -CAcreateserial -days 1 \
    -extfile "$1.ext" -out "$1.crt" 2>/dev/null
  rm "$1.csr" "$1.ext"; echo "issued $1  $3  by $2"
}
ca ca "Kestrel bench workload CA"
leaf dispatch ca spiffe://kestrel.example/dispatch sa-dispatch
leaf shipment-api ca spiffe://kestrel.example/shipment-api sa-api
leaf driver-gateway ca spiffe://kestrel.example/driver-gateway sa-gateway
ca stray "Somebody else's CA"
leaf stray-api stray spiffe://kestrel.example/shipment-api sa-api
chmod 644 ./*.key   # bench only: the sidecars run as another user
