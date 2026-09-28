#!/bin/sh
# realm.sh [--live] - the sign-in decisions (policy/identity) under BOTH engines (ADR-0002),
# then applied: to identity/realm.json before import, or with --live to what the
# bench Keycloak is actually running (kcadm reads the realm and its clients).
cd "$(dirname "$0")/.." || exit 2
V="-v $PWD:/r:ro"
o=$(docker run --rm --network none $V openpolicyagent/opa:1.21.0 test /r/policy/identity 2>&1); a=$?
c=$(docker run --rm --network none $V -w /r openpolicyagent/conftest:v0.70.1 verify --no-color \
  -p policy/identity 2>&1); b=$?
echo "opa test         $(echo "$o" | grep -E '^(PASS|FAIL):' | tr '\n' ' ')"
echo "conftest verify  $(echo "$c" | grep 'tests,')"
f=identity/realm.json
if [ "$1" = "--live" ]; then
  mkdir -p identity/.bench; f=identity/.bench/live-realm.json
  python3 - > $f <<'PY' || exit 2
import json, subprocess
kc = lambda p: json.loads(subprocess.run(["sh", "identity/kc.sh", "get", p, "-r", "kestrel"],
                          capture_output=True, text=True, check=True).stdout)
r = kc("realms/kestrel"); r["clients"] = [c for c in kc("clients") if c["clientId"].startswith("customer-")]
print(json.dumps(r))
PY
fi
t=$(docker run --rm --network none $V -w /r openpolicyagent/conftest:v0.70.1 test --no-color \
  -p policy/identity --namespace kestrel.realm $f 2>&1); d=$?
echo "$t" | grep -E '^FAIL' | sed 's/^FAIL - [^ ]* - kestrel.realm - /FAIL  /'
echo "conftest test    $f: $(echo "$t" | grep 'tests,')"
[ $a -eq 0 ] && [ $b -eq 0 ] && [ $d -eq 0 ] || { echo "FAIL sign-in decisions"; exit 1; }
echo "OK   sign-in decisions hold in $f"
