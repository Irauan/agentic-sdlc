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
# The lock and the three lists only read, so they run at the same time.
out=$(mktemp -d); trap 'rm -rf "$out"' EXIT
bash "$here/check-lock.sh" "$issue" "$task" > "$out/lock" 2>&1 & checking=$!
pids=()
for node in run-tests verify review; do bash "$here/checklist.sh" "$issue" "$task" "$node" > "$out/$node" 2>&1 & pids+=($!); done
i=0
for node in run-tests verify review; do wait "${pids[i++]}" || fail "- $(<"$out/$node")"; done
lock=$(<"$out/lock"); wait "$checking" || lock=${lock:-The lock could not be checked.}
expected=$(jq -n --slurpfile t "$out/run-tests" --slurpfile v "$out/verify" --slurpfile r "$out/review" \
  '{"run-tests": ($t[0] | map(.item)), verify: ($v[0] | map(.item)), review: ($r[0] | map(.item))}')

reasons=$(printf '%s\n' "$record" "$expected" | jq -rs -f "$here/verdict.jq" --arg task "$task" --arg head "$head" --arg lock "$lock" | tr -d '\r')
[[ -z $reasons ]] || fail "$reasons"
echo PASS
