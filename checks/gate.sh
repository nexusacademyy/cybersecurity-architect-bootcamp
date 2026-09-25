#!/bin/sh
# gate.sh - the one script a pipeline runs before a change to iac/ ships.
# Exit 0: every stage passed. Exit 1: the build fails. Nothing is applied.
cd "$(dirname "$0")/.." || exit 2
echo "gate on $(git rev-parse --short HEAD) + working tree"
fail=0
stage() {
  printf '%-22s' "$1"; shift
  if out=$("$@" 2>&1); then echo PASS; return; fi
  echo FAIL; fail=1
  echo "$out" | grep -E '^(FAIL -|OPEN|EXPIRED|INLINE|INVALID)' | cut -c1-90 | sed 's/^/  /'
}
stage "organisation rules" sh checks/iac.sh
stage "scanners ran" sh scanners/scan-all.sh
stage "finding decisions" sh scanners/triage.sh
if [ $fail -ne 0 ]; then echo "GATE FAILED - the build stops here"; exit 1; fi
echo "GATE PASSED"
