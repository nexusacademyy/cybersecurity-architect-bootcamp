#!/bin/sh
# secrets/pii.sh encrypt <name> "<text>" | decrypt <name> [who] | rewrap <name> | retire <version>
# encrypt/decrypt run as pii-app (or [who]), rewrap as pii-rewrap. Ciphertext kept in
# secrets/.bench/<name>.txt; rewrap keeps the previous one in <name>-before.txt;
# retire runs as key-custodian: ciphertext from key versions up to <version> no longer decrypts.
cd "$(dirname "$0")/.." || exit 1
f="secrets/.bench/$2.txt"
case "$1" in
  encrypt)
    p=$(printf '%s' "$3" | base64 -w0)
    sh secrets/bao.sh pii-app write -field=ciphertext transit/encrypt/shipment-pii plaintext="$p" > "$f" &&
      cat "$f" && echo ;;
  decrypt)
    sh secrets/bao.sh "${3:-pii-app}" write -field=plaintext transit/decrypt/shipment-pii ciphertext="$(cat "$f")" |
      base64 -d && echo ;;
  rewrap)
    c=$(sh secrets/bao.sh pii-rewrap write -field=ciphertext transit/rewrap/shipment-pii ciphertext="$(cat "$f")") &&
      cp "$f" "secrets/.bench/$2-before.txt" && echo "$c" > "$f" && echo "$c" ;;
  retire)
    sh secrets/bao.sh key-custodian write transit/keys/shipment-pii/config \
      min_decryption_version=$(($2 + 1)) | grep min_decryption_version ;;
esac
