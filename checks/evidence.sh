#!/bin/sh
# evidence.sh [--write] - checks the evidence index in review/claims.yaml.
cd "$(dirname "$0")/.." || exit 2
YQ=mikefarah/yq:4.53.6
j=$(docker run --rm -i --network none $YQ -o=json . < review/claims.yaml) || exit 2
exec python3 checks/evidence.py "$j" "$@"
