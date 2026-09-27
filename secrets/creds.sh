#!/bin/sh
# secrets/creds.sh - the Shipment API asks OpenBao for a database credential, as itself.
# Keeps the answer in secrets/.bench/creds.json; prints everything except the password.
cd "$(dirname "$0")/.." || exit 1
sh secrets/bao.sh shipment-api read -format=json database/creds/shipment-reader > secrets/.bench/creds.json || exit 1
jq -r '"username:   \(.data.username)", "lease:      \(.lease_id)",
  "expires in: \(.lease_duration) seconds, renewable: \(.renewable)",
  "password:   (not shown, \(.data.password | length) characters)"' secrets/.bench/creds.json
