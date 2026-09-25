#!/bin/sh
# call.sh FROM URL [options] - one request from inside service FROM's container.
f=$1; shift
docker exec "sa-$f" python3 /repo/network/call.py "$@"
