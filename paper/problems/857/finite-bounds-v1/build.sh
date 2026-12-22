#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
out=$(mktemp -d "${TMPDIR:-/tmp}/sunflower-857.XXXXXXXX")
export SOURCE_DATE_EPOCH=1797811200 FORCE_SOURCE_DATE=1 TZ=UTC
for pass in 1 2; do
  pdflatex -interaction=nonstopmode -halt-on-error -output-directory="$out" paper.tex >"$out/build.log" || {
    tail -24 "$out/build.log"
    exit 1
  }
done
if grep -E 'Overfull|Underfull|Warning|Missing character' "$out/build.log"; then exit 1; fi
test "$(grep -c BOOKMARK "$out/paper.out")" -eq 16
echo "PDF built at $out/paper.pdf"
if cmp -s paper.pdf "$out/paper.pdf"; then
  echo 'PASS identical PDF'
else
  echo 'The rebuilt PDF differs. Check TeX and font versions before comparing content.'
  exit 1
fi
