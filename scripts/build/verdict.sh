#!/usr/bin/env bash
# Decide whether the work passes: verdict.sh <issue> <task or all>. Prints PASS, or FAIL and one line per reason.
# Exits 0 only on PASS. Anything missing is a FAIL.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
fail() { printf 'FAIL\n%s\n' "$1"; exit 1; }
[[ $# == 2 ]] || fail "- Usage: verdict.sh <issue> <task or all>"
issue=$1 task=$2
record=$(read_record "$issue" 2>&1) || fail "- $record"
head=$(task_head "$record" "$task" 2>&1) || fail "- $head"
lock=$(bash "$here/check-lock.sh" "$issue" "$task" 2>&1) || lock=${lock:-The lock could not be checked.}
expected='{}'
for node in run-tests verify review; do
  items=$(bash "$here/checklist.sh" "$issue" "$task" "$node" 2>&1) || fail "- $items"
  expected=$(printf '%s\n' "$expected" "$items" | jq -s --arg node "$node" '.[0] + {($node): (.[1] | map(.item))}')
done

reasons=$(printf '%s\n' "$record" "$expected" | jq -rs -f "$here/verdict.jq" --arg task "$task" --arg head "$head" --arg lock "$lock" | tr -d '\r')
[[ -z $reasons ]] || fail "$reasons"
echo PASS
