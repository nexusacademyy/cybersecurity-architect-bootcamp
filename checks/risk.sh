#!/bin/sh
# risk.sh - the register must match risk/schema.json (pinned OPA's json.match_schema),
# and every attribute and control it names must exist. yq and OPA run with no network.
YQ=mikefarah/yq:4.53.6; OPA=openpolicyagent/opa:1.21.0
y() { docker run --rm -i --network none $YQ -o=json . < "$1"; }
r=$(y risk/register.yaml) || exit 2
v=$(echo "$r" | docker run --rm -i --network none -v "$PWD/risk:/r:ro" $OPA \
    eval -f json -I -d /r/schema.json 'json.match_schema(input, data)') || exit 2
exec python3 checks/risk.py "$r" "$v" "$(y attributes/profile.yaml)" "$(y controls/register.yaml)"
