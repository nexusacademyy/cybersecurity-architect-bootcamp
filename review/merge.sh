#!/bin/sh
# merge.sh BRANCH - a design branch reaches main only through its review.
cd "$(dirname "$0")/.." || exit 2
b=$1; [ -n "$b" ] || { echo "usage: sh review/merge.sh BRANCH"; exit 2; }
git checkout -q "$b" || exit 2
if ! sh review/review.sh --base main > /dev/null; then
  git checkout -q main; echo "merge refused: the review of $b fails"; exit 1
fi
git checkout -q main && git merge -q --no-ff "$b" -m "Merge $b - review passed" \
  && echo "merged $b into main"
