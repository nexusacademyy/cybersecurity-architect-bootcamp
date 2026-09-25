#!/bin/sh
# can.sh TENANT:ACCOUNT VERB RESOURCE NAMESPACE - asks the API server one question.
printf '%s %s %s in %s: ' "$1" "$2" "$3" "$4"
sh platform/k.sh auth can-i "$2" "$3" -n "$4" --as="system:serviceaccount:$1"; true
