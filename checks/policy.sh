#!/bin/sh
# policy.sh - the access policy's tests under BOTH engines (ADR-0002):
# opa test (OPA 1.21.0) and conftest verify (Conftest 0.70.1, embedded OPA 1.20.2).
# Conftest needs the data files named with --data; opa test loads them itself.
cd "$(dirname "$0")/.." || exit 2
o=$(docker run --rm -v "$PWD/policy:/p:ro" openpolicyagent/opa:1.21.0 test /p/zt 2>&1); a=$?
c=$(docker run --rm -v "$PWD/policy:/p:ro" -w / openpolicyagent/conftest:v0.70.1 \
  verify --no-color --policy /p/zt --data /p/zt 2>&1); b=$?
echo "opa test         $(echo "$o" | grep -E '^(PASS|FAIL):' | tr '\n' ' ')"
echo "conftest verify  $(echo "$c" | grep 'tests,')"
if [ $a -ne 0 ] || [ $b -ne 0 ]; then echo "FAIL policy tests"; exit 1; fi
echo "OK policy tests pass under both engines"
