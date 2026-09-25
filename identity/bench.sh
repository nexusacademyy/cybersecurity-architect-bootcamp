#!/bin/sh
# bench.sh up|down|ps|discovery - Keycloak 26 in DEVELOPMENT MODE (start-dev), this machine only.
# Development mode is never production: production runs `start` with TLS, a real
# database and a fixed hostname. The admin password is made here and kept in .bench/.
d=$(dirname "$0")
case "$1" in
up)
  mkdir -p "$d/.bench"; pw="$d/.bench/admin.pw"
  [ -f "$pw" ] || head -c 18 /dev/urandom | base64 | tr -d '/+=' > "$pw"
  docker run -d --name sa-idp -m 1g -p 127.0.0.1:8180:8080 \
    -e KC_BOOTSTRAP_ADMIN_USERNAME=bench-admin -e KC_BOOTSTRAP_ADMIN_PASSWORD="$(cat "$pw")" \
    quay.io/keycloak/keycloak:26.7.4 start-dev >/dev/null || exit 1
  i=0
  until curl -sf -o /dev/null http://127.0.0.1:8180/realms/master; do
    i=$((i+1)); [ $i -gt 90 ] && { echo "sa-idp did not start"; exit 1; }; sleep 1
  done
  docker logs sa-idp 2>&1 | grep -o 'Running the server in development mode.*'
  docker exec sa-idp /opt/keycloak/bin/kcadm.sh config credentials --server http://localhost:8080 \
    --realm master --user bench-admin --password "$(cat "$pw")" >/dev/null 2>&1 || exit 1
  echo "sa-idp up: http://127.0.0.1:8180 (development mode)" ;;
down) docker rm -f sa-idp >/dev/null 2>&1; echo "sa-idp down" ;;
discovery) curl -s http://127.0.0.1:8180/realms/kestrel/.well-known/openid-configuration ;;
ps) docker ps --filter name=sa-idp --format '{{.Names}}  {{.Image}}  {{.Status}}' ;;
*) echo "usage: bench.sh up|down|ps|discovery"; exit 2 ;;
esac
