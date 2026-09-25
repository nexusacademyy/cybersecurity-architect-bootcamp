#!/bin/sh
# threat-models/pytm.sh - run the Python threat model in a pinned container (pytm + Graphviz).
set -e
IMG=sa-pytm:1.4.0
TM=threat-models/tm.py
OUT=threat-models/build
docker image inspect $IMG >/dev/null 2>&1 ||
  docker build -q -t $IMG -f threat-models/pytm.Dockerfile threat-models >/dev/null
mkdir -p $OUT
run() { docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD:/repo" -w /repo \
        $IMG sh -c "$1"; }
case "$1" in
version) run 'pip show pytm | grep ^Version; dot -V 2>&1' ;;
dfd)    run "python $TM --dfd | dot -Tpng -o $OUT/dfd.png"
        echo "wrote $OUT/dfd.png" ;;
report) run "python $TM --report threat-models/report.md > $OUT/report.md"
        echo "wrote $OUT/report.md" ;;
check)  # are the committed DFD and report what the model says today?
  T=$(mktemp -d); cp -r $OUT "$T/was"; "$0" dfd >/dev/null; "$0" report >/dev/null
  if diff -rq "$T/was" $OUT; then echo "OK    dfd.png and report.md match threat-models/tm.py"
  else echo "FAIL  generated files are stale: run dfd and report, commit"
       rm -rf $OUT; cp -r "$T/was" $OUT; rm -rf "$T"; exit 1   # leave the tree as it was
  fi; rm -rf "$T" ;;
*)      run "python $TM $*" ;;
esac
