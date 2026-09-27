#!/bin/sh
# body.sh BYTES - ana posts a booking whose body is BYTES long, through the gateway.
d=$(cd "$(dirname "$0")/.." && pwd)
python3 "$d/identity/login.py" ana.acme > /dev/null || exit 1
t=$(cat "$d/identity/.bench/last-token.jwt")
head -c "$1" /dev/zero | tr '\0' 'x' > /tmp/gw.booking
r=$(curl -s -o /tmp/gw.body -w '%{http_code}' -X POST --data-binary @/tmp/gw.booking \
  -H "authorization: Bearer $t" -H 'content-type: application/json' http://127.0.0.1:9580/bookings)
echo "POST /bookings, body $1 bytes -> HTTP $r  $(head -c 60 /tmp/gw.body)"; echo ""
