#!/bin/sh
# knock.sh FROM TO - can service FROM open a TCP connection to service TO,
# on any address TO has? Asked from inside FROM's own container.
port=$(jq -r ".services.\"$2\".port" network/segments.json)
ips=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}} {{end}}' "sa-$2")
docker exec "sa-$1" python3 -c "
import socket, sys
for ip in sys.argv[2:]:
    try:
        socket.create_connection((ip, int(sys.argv[1])), 1).close(); print('$1 -> $2: connects'); break
    except OSError as e:
        last = e
else:
    print('$1 -> $2: no connection (%s)' % (getattr(last, 'strerror', None) or last))
" "$port" $ips
