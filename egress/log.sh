#!/bin/sh
# log.sh - what the egress proxy let out, and what it refused, one line each.
sleep 1   # the proxy writes its log in batches
docker logs sa-egress 2>&1 | grep '^egress '
echo "requests: $(docker logs sa-egress 2>&1 | grep -c '^egress ')"
