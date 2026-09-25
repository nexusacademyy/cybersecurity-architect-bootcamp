#!/bin/sh
# diagrams.sh - the committed diagrams must be what the model draws TODAY.
# Export again into a scratch folder and compare: any difference is drift.
t=.sa-diagrams; w=model/workspace.dsl; rm -rf $t; fail=0
toolchain/structurizr.sh export -w $w -f mermaid -o $t/mermaid >/dev/null
toolchain/structurizr.sh export -w $w -f plantuml/c4plantuml -o $t/plantuml >/dev/null
for f in $t/*/*; do
  g=model/diagrams/${f#$t/}
  cmp -s $f $g || { echo "FAIL  $g is stale"; fail=$((fail+1)); }
  [ -f ${g%.*}.svg ] || { echo "FAIL  ${g%.*}.svg is missing"; fail=$((fail+1)); }
done
n=$(ls $t/*/* | wc -l); rm -rf $t
[ $fail -eq 0 ] && echo "OK    $n diagram sources match the model" || echo "FAIL  $fail problems"
exit $fail
