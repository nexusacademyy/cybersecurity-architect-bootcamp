#!/bin/sh
# ask.sh USER RELATION OBJECT - one access question to the bench store.
r=$(sh "$(dirname "$0")/fga.sh" query check "user:$1" "$2" "$3" | jq -r 'if .allowed then "ALLOWED" else "denied" end')
echo "$1  $2  $3  ->  $r"
