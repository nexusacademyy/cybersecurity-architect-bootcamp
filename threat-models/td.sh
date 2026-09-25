#!/bin/sh
# threat-models/td.sh - OWASP Threat Dragon for this repository. DEVELOPMENT MODE - never production.
# Keys are generated on this machine and kept OUTSIDE the repository, in ~/.sa-td/td.env.
set -e
IMG=owasp/threat-dragon:v2.6.2
ENV="$HOME/.sa-td/td.env"
case "$1" in
up)
  if [ ! -f "$ENV" ]; then
    mkdir -p "$(dirname "$ENV")"; umask 077
    k() { openssl rand -hex 16; }
    printf "ENCRYPTION_KEYS='[{\"isPrimary\": true, \"id\": 0, \"value\": \"%s\"}]'\n" "$(k)" > "$ENV"
    printf 'ENCRYPTION_JWT_SIGNING_KEY=%s\nENCRYPTION_JWT_REFRESH_SIGNING_KEY=%s\n' "$(k)" "$(k)" >> "$ENV"
    printf 'NODE_ENV=development\nSERVER_API_PROTOCOL=http\n' >> "$ENV"
  fi
  docker rm -f sa-threatdragon >/dev/null 2>&1 || true
  docker run -d --name sa-threatdragon -p 127.0.0.1:8094:3000 -v "$ENV:/app/.env:ro" "$IMG" >/dev/null
  until docker logs sa-threatdragon 2>&1 | grep -q 'listening'; do sleep 1; done
  echo "Threat Dragon up on http://127.0.0.1:8094 (development mode)" ;;
version) docker run --rm --entrypoint node "$IMG" -p "require('/app/td.server/package.json').version" ;;
down) docker rm -f sa-threatdragon >/dev/null && echo stopped ;;
*) echo "usage: td.sh up|version|down"; exit 2 ;;
esac
