#!/bin/sh
# aitools.sh - the assistant's tool policy (ai/policy) under BOTH engines (ADR-0002).
cd "$(dirname "$0")/.." || exit 2
V="-v $PWD:/r:ro"
o=$(docker run --rm --network none $V openpolicyagent/opa:1.21.0 test /r/ai/policy 2>&1); a=$?
c=$(docker run --rm --network none $V -w /r openpolicyagent/conftest:v0.70.1 verify --no-color \
  -p ai/policy 2>&1); b=$?
echo "$o" | grep -E '^FAIL' | head -5
echo "opa test         $(echo "$o" | grep -E '^(PASS|FAIL):' | tr '\n' ' ')"
echo "conftest verify  $(echo "$c" | grep 'tests,')"
if [ $a -ne 0 ] || [ $b -ne 0 ]; then echo "FAIL assistant tool policy"; exit 1; fi
echo "OK   assistant tool policy: the model proposes, the policy decides"
