#!/bin/sh
# fetch.sh - download the CSF 2.0 data into controls/csf2/data/ (git-ignored); refuse a core file
# whose sha256 is not the pinned one. The refs export carries no pin (see sources.conf).
cd "$(dirname "$0")" || exit 2
mkdir -p data
grep -v '^#' sources.conf | while IFS='|' read -r name ver url sum; do
  ext=json; [ "$name" = refs ] && ext=xlsx
  f="data/$name-$ver.$ext"; how=present
  [ -s "$f" ] || { curl -sfL -o "$f" "$url" || { echo "FAIL  $name: download failed"; exit 1; }; how=downloaded; }
  kb=$(( $(wc -c < "$f") / 1024 ))
  if [ "$sum" = - ]; then echo "OK    $name  $ver  $how  ${kb} KB  not pinned: the extract is"; continue; fi
  if echo "$sum  $f" | sha256sum -c --quiet >/dev/null 2>&1; then
    echo "OK    $name  $ver  $how  ${kb} KB  sha256 matches sources.conf"
  else
    echo "FAIL  $name  $ver  sha256 does NOT match sources.conf"; rm -f "$f"; exit 1
  fi
done
