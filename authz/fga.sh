#!/bin/sh
# fga.sh - the OpenFGA command line (container), working in authz/, pointed at the bench.
d=$(cd "$(dirname "$0")" && pwd)
s=""; [ -f "$d/.bench/store.id" ] && s=$(cat "$d/.bench/store.id")
docker run --rm --network host -v "$d":/authz -w /authz -e FGA_API_URL=http://127.0.0.1:8280 \
  -e FGA_STORE_ID="$s" openfga/cli:v0.8.1 "$@"
