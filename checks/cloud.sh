#!/bin/sh
# cloud.sh - the cloud organisation (cloud/org.yaml) against the SRA layout
# rules; the service control policies (cloud/scps/) against the organisation
# and the infrastructure code; then the rules' own tests under BOTH engines.
cd "$(dirname "$0")/.." || exit 2
V="-v $PWD:/r:ro"
C="docker run --rm $V -w /r openpolicyagent/conftest:v0.70.1"
t=$($C test --no-color -p policy/cloud --namespace kestrel.cloud cloud/org.yaml 2>&1); a=$?
s=$($C test --no-color --combine -p policy/cloud --namespace kestrel.scp cloud/org.yaml \
  cloud/scps/*.json $(find iac/envs -name '*.tf' | sort) 2>&1); e=$?
o=$(docker run --rm $V openpolicyagent/opa:1.21.0 test /r/policy/cloud 2>&1); b=$?
c=$($C verify --no-color -p policy/cloud 2>&1); d=$?
echo "$t" | grep '^FAIL'
echo "$s" | grep '^FAIL' | sed 's/^FAIL - Combined - kestrel.scp - /FAIL /'
echo "organisation     $(echo "$t" | grep 'tests\?,')"
echo "SCPs             $(ls cloud/scps/*.json 2>/dev/null | wc -l) files, $(echo "$s" | grep -c '^FAIL') failing"
echo "opa test         $(echo "$o" | grep -E '^(PASS|FAIL):')"
echo "conftest verify  $(echo "$c" | grep 'tests,')"
if [ $a -ne 0 ] || [ $b -ne 0 ] || [ $d -ne 0 ] || [ $e -ne 0 ]; then echo "FAIL cloud organisation"; exit 1; fi
echo "OK cloud organisation follows the SRA layout and its own guardrails"
