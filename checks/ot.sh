#!/bin/sh
# ot.sh - ot/model.yaml against the OT rules (policy/ot), then the rules'
# own tests under BOTH engines (ADR-0002). Conftest reads the YAML itself.
cd "$(dirname "$0")/.." || exit 2
V="-v $PWD:/r:ro"
t=$(docker run --rm --network none $V -w /r openpolicyagent/conftest:v0.70.1 test --no-color \
  -p policy/ot --namespace kestrel.ot ot/model.yaml 2>&1); a=$?
o=$(docker run --rm --network none $V openpolicyagent/opa:1.21.0 test /r/policy/ot 2>&1); b=$?
c=$(docker run --rm --network none $V -w /r openpolicyagent/conftest:v0.70.1 verify --no-color \
  -p policy/ot 2>&1); d=$?
echo "$t" | grep '^FAIL' | sed 's| - ot/model.yaml - kestrel.ot - | |'
echo "model            $(echo "$t" | grep 'tests\?,')"
echo "opa test         $(echo "$o" | grep -E '^(PASS|FAIL):' | tr '\n' ' ')"
echo "conftest verify  $(echo "$c" | grep 'tests,')"
if [ $a -ne 0 ] || [ $b -ne 0 ] || [ $d -ne 0 ]; then echo "FAIL OT zones and conduits"; exit 1; fi
echo "OK   OT zones and conduits: no conduit from an enterprise zone reaches the line"
