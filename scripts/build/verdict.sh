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

reasons=$(printf '%s\n' "$record" "$expected" | jq -rs --arg task "$task" --arg head "$head" --arg lock "$lock" '
  .[0] as $run | .[1] as $expected
  | def of_task: (.task | tostring) == $task;
  ($lock | gsub("\r"; "") | split("\n")[] | select(. != "")),
  (select([$run.locks[] | select($task == "all" or of_task)] == []) | "No test or manual check is locked."),
  ($run.findings[] | select(.status == "" and ($task == "all" or (.found.task | tostring) == $task)) | "Finding \(.number) is open: \(.problem)"),
  ($run.questions[] | select(of_task and .answer == null) | "Question \(.number) has no answer: \(.reason)"),
  ($run.work[$task].active[] | "The node \(.node) is still running."),
  (if $task == "all" then $run.work | to_entries[] | select(.key != "all" and .value.state != "joined") | "Task \(.key) has not joined the feature branch." else empty end),
  ("run-tests", "verify", "review" | . as $node
    # A task without scenarios and manual checks needs no verification.
    | select($node != "verify" or $expected.verify != [])
    | ([$run.runs[] | select(of_task and .node == $node)] | last) as $last
    | if $last == null then "The node \($node) did not run."
      elif $last.commit != $head then "The node \($node) ran on commit \($last.commit[:7]), and the branch is at \($head[:7])."
      else
        (select($last.result != "pass") | "The result of \($node) is \($last.result)."),
        ($expected[$node] - [$last.checklist[].item] | .[] | "The item \(.) of \($node) was not answered."),
        ($last.checklist[] | select(.result == "fail") | "The item \(.item) of \($node) failed."),
        ($last.checklist[] | select(.result | IN("pass", "fail", "not applicable") | not) | "The item \(.item) of \($node) has no result."),
        ($last.checklist[] | select(.evidence | type != "string" or (test("[^ \t\n]") | not)) | "The item \(.item) of \($node) has no evidence.")
      end)
  | "- \(.)"' | tr -d '\r')
[[ -z $reasons ]] || fail "$reasons"
echo PASS
