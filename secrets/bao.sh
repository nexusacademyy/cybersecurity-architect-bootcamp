#!/bin/sh
# secrets/bao.sh <who> <bao arguments> - the bao CLI inside sa-bao, as ONE identity.
# admin = the dev server's root token (bench only); anyone else = the token apply.sh
# issued to that service, in secrets/.bench/<who>.token (never committed).
cd "$(dirname "$0")/.." || exit 1
who=$1; shift
if [ "$who" = admin ]; then T=dev-only-root; else T=$(cat "secrets/.bench/$who.token") || exit 1; fi
exec docker exec -e BAO_ADDR=http://127.0.0.1:8200 -e BAO_TOKEN="$T" sa-bao bao "$@"
