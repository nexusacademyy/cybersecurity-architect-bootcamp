#!/bin/sh
# who.sh OBJECT RELATION - every user the bench store says holds RELATION on OBJECT.
u=$(sh "$(dirname "$0")/fga.sh" query list-users --object "$1" --relation "$2" --user-filter user \
  | jq -r '[.users[].object.id] | sort | join(" ")')
echo "$1  $2:  $u"
