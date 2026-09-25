#!/bin/sh
# out.sh URL - the Partner Exchange calls URL the only way it is allowed to: via the proxy.
docker exec sa-exchange python3 /repo/network/call.py "$1" --proxy http://sa-egress:3128
