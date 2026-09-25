#!/bin/sh
# structure.sh - the shape of this repository is a claim. Check it.
fail=0
for d in */; do
  d=${d%/}
  [ -f "$d/README.md" ] || { echo "FAIL  $d/ has no README.md"; fail=1; }
done
n=0
for a in decisions/[0-9]*.md; do
  [ -f "$a" ] || continue
  n=$((n+1))
  grep -q '^status: ' "$a" || { echo "FAIL  $a has no status"; fail=1; }
done
dirs=$(ls -d */ | wc -l)
[ $fail -eq 0 ] && echo "OK    directories: $dirs   decision records: $n"
exit $fail
