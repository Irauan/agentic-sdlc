#!/usr/bin/env bash
# Run every scripts/test-*.sh at the same time: `bash scripts/test.sh`. Each runs in its own temporary repository, so they do not
# share anything. Prints the output of each one that fails, and exits 1 when any fails.
set -uo pipefail
cd "$(dirname "$0")"
out=$(mktemp -d); trap 'rm -rf "$out"' EXIT
for t in test-*.sh; do { bash "$t" > "$out/$t.log" 2>&1 || mv "$out/$t.log" "$out/$t.fail"; } & done
wait
failed=0
for f in "$out"/*.fail; do
  [[ -e $f ]] || continue
  t=${f##*/}; t=${t%.fail}
  cat "$f"; echo "FAIL scripts/$t"; failed=1
done
(( failed )) || echo "All $(ls test-*.sh | wc -l) test files passed."
exit $failed
