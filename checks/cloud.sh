#!/bin/sh
# cloud.sh - the cloud organisation (cloud/org.yaml) against the SRA layout
# rules, then the rules' own tests under BOTH engines (ADR-0002).
cd "$(dirname "$0")/.." || exit 2
V="-v $PWD:/r:ro"
t=$(docker run --rm $V -w /r openpolicyagent/conftest:v0.70.1 test --no-color \
  -p policy/cloud --namespace kestrel.cloud cloud/org.yaml 2>&1); a=$?
o=$(docker run --rm $V openpolicyagent/opa:1.21.0 test /r/policy/cloud 2>&1); b=$?
c=$(docker run --rm $V -w /r openpolicyagent/conftest:v0.70.1 verify --no-color \
  -p policy/cloud 2>&1); d=$?
echo "$t" | grep '^FAIL'
echo "organisation     $(echo "$t" | grep 'tests\?,')"
echo "opa test         $(echo "$o" | grep -E '^(PASS|FAIL):')"
echo "conftest verify  $(echo "$c" | grep 'tests,')"
if [ $a -ne 0 ] || [ $b -ne 0 ] || [ $d -ne 0 ]; then echo "FAIL cloud organisation"; exit 1; fi
echo "OK cloud organisation follows the SRA layout"
