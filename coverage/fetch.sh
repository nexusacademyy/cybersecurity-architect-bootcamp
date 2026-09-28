#!/bin/sh
# fetch.sh - download the pinned knowledge bases into coverage/data/ (git-ignored)
# and refuse any file whose sha256 is not the one in sources.conf.
cd "$(dirname "$0")" || exit 2
mkdir -p data; fail=0
grep -v '^#' sources.conf | while IFS='|' read -r name ver url sum; do
  f="data/$name-$ver.json"; how=present
  [ -s "$f" ] || { curl -sfL -o "$f" "$url" || { echo "FAIL  $name: download failed"; exit 1; }; how=downloaded; }
  mb=$(( $(wc -c < "$f") / 1048576 ))
  if echo "$sum  $f" | sha256sum -c --quiet >/dev/null 2>&1; then
    echo "OK    $name  version $ver  $how  ${mb} MB  sha256 matches sources.conf"
  else
    echo "FAIL  $name  version $ver  sha256 does NOT match sources.conf"; rm -f "$f"; exit 1
  fi
done
