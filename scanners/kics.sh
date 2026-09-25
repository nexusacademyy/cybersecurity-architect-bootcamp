#!/bin/sh
# KICS on this repository's own IaC, nothing else. Full JSON: scanners/out/.
# KICS exits by the highest severity it found (60 critical ... 20 info, 0 none).
mkdir -p scanners/out
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD:/w" -w /w checkmarx/kics:v2.1.20 scan -p iac \
  -o /w/scanners/out --report-formats json --output-name kics --no-progress --disable-secrets \
  "$@" > /dev/null 2>&1
echo "kics exit code: $?"
python3 scanners/summary.py kics scanners/out/kics.json
