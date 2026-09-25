#!/bin/sh
# stats.sh - what Dispatch's sidecar has refused since it started, from its own counters.
docker exec sa-dispatch wget -qO- 'http://127.0.0.1:9901/stats?filter=listener.0.0.0.0_8443.ssl.(handshake|fail_verify)' \
  | sed 's/listener.0.0.0.0_8443.//'
