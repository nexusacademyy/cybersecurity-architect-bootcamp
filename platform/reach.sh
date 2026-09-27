#!/bin/sh
# reach.sh NS POD HOST - can this pod open http://HOST:8080/ ? Asked from inside the pod, 3 s timeout.
r=$(sh platform/k.sh exec -n "$1" "$2" -- python3 -c "
import urllib.request as u, sys
try: print('REACHED', u.urlopen('http://$3.svc.cluster.local:8080/', timeout=3).status)
except Exception as e: print('BLOCKED', getattr(e, 'reason', e))" 2>&1)
echo "$1/$2 -> $3:8080  $r" | fold -s -w 99
