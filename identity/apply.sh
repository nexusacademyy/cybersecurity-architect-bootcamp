#!/bin/sh
# apply.sh - the realm is code. Delete the bench realm, rebuild it from realm.json,
# then the user profile, then the bench users. (Deleting a realm is a bench move only.)
set -e
d=$(dirname "$0")
sh "$d/kc.sh" delete realms/kestrel >/dev/null 2>&1 || true
sh "$d/kc.sh" create realms -f - < "$d/realm.json" >/dev/null 2>&1
echo "realm kestrel rebuilt from realm.json"
sh "$d/kc.sh" update users/profile -r kestrel -f - < "$d/user-profile.json" >/dev/null 2>&1
echo "user profile: $(jq '.attributes | length' "$d/user-profile.json") attributes"
python3 "$d/users.py" > "$d/.bench/import.json"
sh "$d/kc.sh" create partialImport -r kestrel -o -f - < "$d/.bench/import.json" 2>/dev/null \
  | jq -r '"users added: \(.added)"'
