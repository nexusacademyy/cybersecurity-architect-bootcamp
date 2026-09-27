#!/bin/sh
# call.sh TOKEN METHOD PATH - one request through the gateway, as a client would send it.
# TOKEN: none | ana (signs in now, access token) | idtoken (ana's ID token) | test (policy/ test key)
#        | altered (ana's access token, one claim changed)
d=$(cd "$(dirname "$0")/.." && pwd)
case "$1" in
none) t= ;;
ana|idtoken|altered)
  python3 "$d/identity/login.py" ana.acme > /dev/null || exit 1
  t=$(cat "$d/identity/.bench/last-token.jwt")
  [ "$1" = idtoken ] && t=$(cat "$d/identity/.bench/last-id-token.jwt")
  if [ "$1" = altered ]; then
    p=$(echo "$t" | cut -d. -f2 | tr '_-' '/+'); while [ $(( ${#p} % 4 )) -ne 0 ]; do p="$p="; done
    p=$(echo "$p" | base64 -d | sed 's/acme-tools/birch-supplies/' | base64 -w0 | tr '+/' '-_' | tr -d '=')
    t="$(echo "$t" | cut -d. -f1).$p.$(echo "$t" | cut -d. -f3)"
  fi ;;
test) sh "$d/policy/mint.sh" gw ana customer acme-tools >/dev/null && t=$(cat "$d/policy/.bench/gw.jwt") ;;
*) echo "usage: call.sh none|ana|idtoken|test|altered METHOD PATH"; exit 2 ;;
esac
if [ -n "$t" ]; then
  r=$(curl -s -o /tmp/gw.body -w '%{http_code}' -X "$2" -H "authorization: Bearer $t" "http://127.0.0.1:9580$3")
else
  r=$(curl -s -o /tmp/gw.body -w '%{http_code}' -X "$2" "http://127.0.0.1:9580$3")
fi
echo "$1 $2 $3 -> HTTP $r  $(head -c 56 /tmp/gw.body)"
