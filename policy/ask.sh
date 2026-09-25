#!/bin/sh
# ask.sh WHO METHOD PATH [DEVICE] - one request through the PEP as WHO (a token
# in .bench/, or anyone else = no token). With DEVICE: the mTLS listener, showing
# that phone's certificate. Prints the status and the body the PEP returned.
B=$(cd "$(dirname "$0")" && pwd)/.bench
set -- "$@"; H=""
[ -f "$B/$1.jwt" ] && H="authorization: Bearer $(cat "$B/$1.jwt")"
if [ -n "$4" ]; then
  U="https://localhost:9443$3"; T="--cacert $B/pki/ca.crt"
  [ "$4" != none ] && T="$T --cert $B/pki/$4.crt --key $B/pki/$4.key"
  [ "$4" = none ] && echo "$2 $3 as $1 with no device certificate" || echo "$2 $3 as $1 with $4"
else
  U="http://127.0.0.1:9480$3"; T=""; echo "$2 $3 as $1"
fi
code=$(curl -s $T -o "$B/body" -w '%{http_code}' -X "$2" ${H:+-H "$H"} "$U")
rc=$?; [ $rc -ne 0 ] && { echo "  no HTTP answer: curl exit $rc"; exit 0; }
echo "  $code $(cat "$B/body")"
