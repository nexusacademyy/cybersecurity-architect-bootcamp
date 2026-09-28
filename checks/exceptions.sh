#!/bin/sh
# exceptions.sh [find | show EXnn] [--today YYYY-MM-DD] - the exception register,
# checked against every file that holds a suppression, and against the calendar.
cd "$(dirname "$0")/.." || exit 2
y() { docker run --rm -i --network none mikefarah/yq:4.53.6 -o=json . < "$1"; }
r='{}'; [ -f exceptions/register.yaml ] && { r=$(y exceptions/register.yaml) || exit 2; }
d=$(y scanners/decisions.yaml) && g=$(y supply-chain/grype.yaml) && c=$(y coverage/map.yaml) && o=$(y ot/model.yaml) && k=$(y risk/register.yaml) \
  && n=$(y controls/register.yaml) || exit 2
exec python3 checks/exceptions.py "$r" "$d" "$g" "$c" "$o" "$k" "$n" "$@"
