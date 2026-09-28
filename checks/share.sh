#!/bin/sh
# share.sh - what may leave this repository for a portfolio (ADR-0042): committed, tracked
# files only; EVIDENCE.md current; no private key; no bench state. Writes ../sa-portfolio.tgz.
# A narrow gate for THIS repository - not a replacement for a secret scanner.
cd "$(dirname "$0")/.." || exit 2
fail=0
n=$(git status --short | wc -l)
echo "uncommitted files:              $n"
[ "$n" -eq 0 ] || { echo "REFUSE  share only what is committed"; fail=1; }
if sh checks/evidence.sh --print 2>/dev/null | cmp -s - EVIDENCE.md; then
  echo "EVIDENCE.md:                    current"
else
  echo "REFUSE  EVIDENCE.md is missing or not what review/claims.yaml generates"; fail=1
fi
k=$(git grep -l -e 'PRIVATE'' KEY-----' | wc -l)
echo "private keys in tracked files:  $k"
[ "$k" -eq 0 ] || fail=1
echo "public keys (meant to be seen): $(git grep -l -e 'PUBLIC'' KEY-----' | tr '\n' ' ')"
b=$(git ls-files | grep '/\.bench/' | wc -l)
echo "bench files tracked:            $b"
[ "$b" -eq 0 ] || fail=1
if git check-ignore -q identity/.bench/admin-password; then
  echo "bench directories:              ignored by .gitignore"
else
  echo "REFUSE  .bench/ is not ignored"; fail=1
fi
[ $fail -eq 0 ] || { echo "SHARE REFUSED"; exit 1; }
git archive --format=tar.gz --prefix=sa-arch-repo/ -o ../sa-portfolio.tgz HEAD
echo "wrote ../sa-portfolio.tgz: $(tar tzf ../sa-portfolio.tgz | grep -vc '/$') files, commit $(git rev-parse --short HEAD)"
