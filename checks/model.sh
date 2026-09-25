#!/bin/sh
# model.sh - the model must parse, and pass every Structurizr inspection.
w=model/workspace.dsl
toolchain/structurizr.sh validate -w $w || { echo "FAIL  $w does not parse"; exit 1; }
toolchain/structurizr.sh inspect -w $w > /tmp/sa-inspect.txt
n=$?
grep '|' /tmp/sa-inspect.txt | cut -d'|' -f3 | fold -s -w 100
[ $n -eq 0 ] && echo "OK    $w parses, 0 inspection findings" || echo "FAIL  $n findings"
exit $n
