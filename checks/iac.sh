#!/bin/sh
# iac.sh - Kestrel's organisation rules (policy/iac) on every environment's
# OpenTofu source AND on a fresh offline plan, then the rules' own tests
# under BOTH engines (ADR-0002).
cd "$(dirname "$0")/.." || exit 2
V="-v $PWD:/r:ro"
F=$(find iac/envs -name '*.tf' | sort)
t=$(docker run --rm $V -w /r openpolicyagent/conftest:v0.70.1 test --no-color --parser hcl2 \
  -p policy/iac --namespace kestrel.iac $F 2>&1); a=$?
sh iac/plan.sh > /dev/null || { echo "FAIL no plan"; exit 1; }
p=$(docker run --rm $V -w /r openpolicyagent/conftest:v0.70.1 test --no-color \
  -p policy/iac --namespace kestrel.plan scanners/out/plan.json 2>&1); e=$?
o=$(docker run --rm $V openpolicyagent/opa:1.21.0 test /r/policy/iac 2>&1); b=$?
c=$(docker run --rm $V -w /r openpolicyagent/conftest:v0.70.1 verify --no-color \
  -p policy/iac 2>&1); d=$?
echo "$t" | grep '^FAIL' | sed 's/ - kestrel[.a-z]* - / - /'
echo "source rules     $(echo "$t" | grep 'tests\?,')"
echo "$p" | grep '^FAIL' | sed 's/ - kestrel[.a-z]* - / - /'
echo "plan rules       $(echo "$p" | grep 'tests\?,')"
echo "opa test         $(echo "$o" | grep -E '^(PASS|FAIL):')"
echo "conftest verify  $(echo "$c" | grep 'tests,')"
if [ $a -ne 0 ] || [ $b -ne 0 ] || [ $d -ne 0 ] || [ $e -ne 0 ]; then echo "FAIL iac organisation rules"; exit 1; fi
echo "OK iac follows Kestrel's organisation rules"
