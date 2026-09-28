#!/bin/sh
# matrix.sh - the control selection matrix, checked against the pinned catalogue.
# yq (pinned) reads the four YAML files with no network; matrix.py judges them.
YQ=mikefarah/yq:4.53.6
y() { docker run --rm -i --network none $YQ -o=json . < "$1"; }
r=$(y controls/register.yaml) && m=$(y controls/matrix.yaml) && k=$(y risk/register.yaml) \
  && p=$(y attributes/profile.yaml) || exit 2
exec python3 checks/matrix.py "$r" "$m" "$k" "$p" "$@"
