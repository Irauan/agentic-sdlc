#!/usr/bin/env bash
# Self-check for the definition of ready in docs/definition-of-ready.md: run with `bash scripts/test-refinement-ready.sh`.
set -uo pipefail
doc="$(dirname "$0")/../docs/definition-of-ready.md"
items=$(grep '^- ' "$doc")
if grep -qiE 'at most 10 requirements' <<<"$items"; then
  echo "ok   the Ready list states that a specification has at most 10 requirements"
else
  echo "FAIL the Ready list states that a specification has at most 10 requirements"; echo "$items"; exit 1
fi
