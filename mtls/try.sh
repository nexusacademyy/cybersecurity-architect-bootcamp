#!/bin/sh
# try.sh FROM [CERT] - call Dispatch's sidecar directly from service FROM,
# presenting certificate CERT from mtls/.bench (or none). Prints what came back.
B=/repo/mtls/.bench
opt=""; [ -n "$2" ] && opt="--cert $B/$2.crt --key $B/$2.key"
printf '%s with %s: ' "$1" "${2:-no certificate}"
docker exec "sa-$1" python3 /repo/network/call.py https://sa-dispatch:8443/ --ca $B/ca.crt $opt
