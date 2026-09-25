#!/bin/sh
# kc.sh - Keycloak's admin command line (kcadm.sh), run inside the bench container.
# stdin is passed in only for `-f -` (a file piped in), never otherwise.
case " $* " in *" -f - "*) exec docker exec -i sa-idp /opt/keycloak/bin/kcadm.sh "$@" ;; esac
exec docker exec sa-idp /opt/keycloak/bin/kcadm.sh "$@"
