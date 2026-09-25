#!/bin/sh
# diagrams.sh - draw every view of the model with two renderers. Offline.
set -e
out=model/diagrams; w=model/workspace.dsl; rm -rf $out
toolchain/structurizr.sh export -w $w -f mermaid -o $out/mermaid >/dev/null
toolchain/structurizr.sh export -w $w -f plantuml/c4plantuml -o $out/plantuml >/dev/null
run="docker run --rm --network none -u $(id -u):$(id -g) -v $PWD:/w -w /w"
for f in $out/mermaid/*.mmd; do $run minlag/mermaid-cli:12.0.0 -q -i $f -o ${f%.mmd}.svg; done
$run plantuml/plantuml:1.2026.8 -tsvg $out/plantuml/*.puml
echo "drawn: $(ls $out/*/*.svg | wc -l) SVG from $(ls $out/*/*.mmd $out/*/*.puml | wc -l) sources"
