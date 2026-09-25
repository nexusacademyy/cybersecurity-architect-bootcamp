#!/bin/sh
# triage.sh [--list] [--today YYYY-MM-DD] - every finding in scanners/out/
# needs a decision in scanners/decisions.yaml: owner, reason, expiry.
F=scanners/decisions.yaml
if [ -f "$F" ]; then
  j=$(docker run --rm -i --network none mikefarah/yq:4.53.6 -o=json . < "$F") || exit 2
else
  j='{"decisions": []}'
fi
exec python3 scanners/triage.py "$j" "$@"
