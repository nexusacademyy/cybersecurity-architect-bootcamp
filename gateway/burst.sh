#!/bin/sh
# burst.sh N PATH - ana signs in once, then N GETs through the gateway, as fast as they go.
d=$(cd "$(dirname "$0")/.." && pwd)
python3 "$d/identity/login.py" ana.acme > /dev/null || exit 1
t=$(cat "$d/identity/.bench/last-token.jwt")
i=0; out=""
while [ $i -lt "$1" ]; do
  i=$((i+1))
  out="$out $(curl -s -o /dev/null -D /tmp/gw.head -w '%{http_code}' -H "authorization: Bearer $t" \
    "http://127.0.0.1:9580$2")"
done
echo "GET $2 x $1 ->$out"
echo "last answer: $(grep -i -E '^x-ratelimit' /tmp/gw.head | tr -d '\r' | tr '\n' ' ')"
