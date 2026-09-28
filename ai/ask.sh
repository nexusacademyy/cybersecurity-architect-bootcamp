#!/bin/sh
# ai/ask.sh chat|assist|nokey "text" [max_tokens] - one call through the gateway, printed short.
cd "$(dirname "$0")/.." || exit 2
k="Authorization: Bearer $(cat ai/.bench/key)"; [ "$1" = nokey ] && k="X-No-Key: 1"
r=/v1/chat; [ "$1" = assist ] && r=/v1/assist
b=$(python3 -c 'import json,sys; q=sys.argv[1]; print(json.dumps({"question": q,
 "messages": [{"role": "user", "content": q}], "max_tokens": int(sys.argv[2])}))' "$2" "${3:-128}")
curl -s -m 180 -w '\n%{http_code}' -H "$k" -H 'Content-Type: application/json' \
  -d "$b" "127.0.0.1:8390$r" | python3 "$(dirname "$0")/show.py"
