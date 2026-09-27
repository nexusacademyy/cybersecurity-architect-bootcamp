#!/bin/sh
# api.sh - every contract in api/ against the standard (Conftest 0.70.1), then the
# standard's own tests under BOTH engines (ADR-0002): opa test and conftest verify.
cd "$(dirname "$0")/.." || exit 2
t=$(docker run --rm -v "$PWD:/r:ro" -w /r openpolicyagent/conftest:v0.70.1 test --no-color \
  -p policy/api --namespace kestrel.api api/*.yaml 2>&1); a=$?
o=$(docker run --rm -v "$PWD/policy:/p:ro" openpolicyagent/opa:1.21.0 test /p/api 2>&1); b=$?
c=$(docker run --rm -v "$PWD/policy:/p:ro" -w / openpolicyagent/conftest:v0.70.1 \
  verify --no-color --policy /p/api 2>&1); d=$?
echo "contracts        $(echo "$t" | grep 'tests,')"
echo "$t" | grep '^FAIL' | sed 's/^FAIL - .* - kestrel.api - /  FAIL  /'
echo "opa test         $(echo "$o" | grep -E '^(PASS|FAIL):' | tr '\n' ' ')"
echo "conftest verify  $(echo "$c" | grep 'tests,')"
if [ $a -ne 0 ] || [ $b -ne 0 ] || [ $d -ne 0 ]; then echo "FAIL api standard"; exit 1; fi
echo "OK contracts meet the API standard; its tests pass under both engines"
