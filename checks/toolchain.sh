#!/bin/sh
# toolchain.sh - every tool must print the version pinned for it.
# Each image runs its OWN version command, with no network at all.
pass=0; fail=0; out=toolchain/versions.txt; : > $out
while IFS='|' read tool image want ep args; do
  case "$tool" in '#'*|'') continue ;; esac
  got=$(docker run --rm --network none ${ep:+--entrypoint $ep} \
        "$image" $args 2>&1 </dev/null)
  dig=$(docker image inspect -f '{{index .RepoDigests 0}}' "$image")
  if printf '%s\n' "$got" | grep -qF -- "$want"; then
    pass=$((pass+1)); echo "$tool|$image|${dig#*@}" >> $out
    printf 'PASS  %-16s %-26s %.19s\n' "$tool" "$want" "${dig#*@}"
  else
    fail=$((fail+1)); printf 'FAIL  %-16s wanted: %s\n' "$tool" "$want"
    printf '%s\n' "$got" | grep -v '^ *$' | head -2 | sed 's/^/      got:    /'
  fi
done < toolchain/pins.txt
echo "$pass of $((pass+fail)) pins hold"
[ $fail -eq 0 ]
