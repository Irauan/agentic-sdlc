#!/usr/bin/env bash
# Run the tests on a clean copy of the branch's last commit: run-tests.sh <issue> <task or all>.
# For a task, only its locked tests. With "all", the full suite and the architecture tests. Records the run and a finding for each
# new failure, closes its own findings that pass again, and exits 1 when there is a new failure.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 2 ]] || stop "Usage: run-tests.sh <issue> <task or all>"
issue=$1 task=$2
record=$(read_record "$issue")
head=$(task_head "$record" "$task")
! tests_running "$issue" "$task" || stop "The tests of task $task are already running."
started=$(date -u +%FT%TZ)
bash "$here/check-lock.sh" "$issue" "$task" || stop "The tests did not run, since a locked test changed."

dir=$(record_dir "$issue")
field() { jq -r --arg task "$task" "$1" <<<"$record" | tr -d '\r'; }
if [[ $task != all ]]; then
  [[ -n $(field '[.locks[] | select((.task | tostring) == $task)] | first // empty') ]] || stop "Task $task has no locked tests."
fi
commands=$(jq -r --arg task "$task" -f "$here/commands.jq" <<<"$record" | tr -d '\r')

copy=$dir/clean-$task
work=$(mktemp -d)
drop_copy() { git worktree remove --force "$copy" 2>/dev/null || rm -rf "$copy"; git worktree prune; }
trap 'drop_copy; rm -rf "$work" "$dir/tests-$task.pid"' EXIT
echo $$ > "$dir/tests-$task.pid"

# Runs the command on a commit. Writes its output to $2, and the failures it names, without what changes each time, to $2.failed.
# A command that fails without naming a test is one failure.
run_on() { # run_on <commit> <output file> <command>
  drop_copy
  git worktree add -q --detach "$copy" "$1"
  : > "$2.failed"
  if ( cd "$copy" && bash -c "$3" ) > "$2" 2>&1 </dev/null; then return 0; fi
  bash "$here/failed-tests.sh" "$3" < "$2" > "$2.failed"
  return 1
}

# The last commit gets the blame, unless the failing test can be one locked after the last run, which says nothing about when the
# problem began.
since=\"$head\"
last=$(field '[.runs[] | select((.task | tostring) == $task and .node == "run-tests")] | last | .commit // empty')
newest=$(field '[.locks[] | select((.task | tostring) == $task)] | last | .commit // empty')
if [[ -n $last && -n $newest ]] && ! git merge-base --is-ancestor "$newest" "$last"; then since=null; fi

failures='[]' n=0
mkdir -p "$dir/evidence"
while IFS= read -r command; do
  [[ -n $command ]] || continue
  n=$((n+1)) now=$work/now-$n before=$work/before-$n
  run_on "$head" "$now" "$command" && status=0 || status=1
  saved=$dir/evidence/run-tests-$task-$(git rev-parse --short "$head")-$n.txt
  { echo "$ $command"; cat "$now"; } > "$saved"
  [[ $status == 1 ]] || continue
  : > "$before.failed"
  if [[ $task == all ]]; then
    run_on "$(field .base)" "$before" "$command" || true
    # A command that names no test only failed before when it said the same.
    if [[ $(cat "$now.failed") == "$command" ]] && ! diff -q "$now" "$before" >/dev/null; then : > "$before.failed"; fi
  fi
  failures=$(jq --rawfile failed "$now.failed" --rawfile before "$before.failed" --argjson since "$since" --arg saved "evidence/$(basename "$saved")" --arg task "$task" \
    -f "$here/failures.jq" <<<"$failures")
done <<<"$commands"

ran=$(jq -Rs 'gsub("\r"; "") | split("\n") | map(select(. != "") | "`\(.)`") | join(" and ")' <<<"$commands")
bash "$here/checklist.sh" "$issue" "$task" run-tests | jq --argjson failures "$(jq 'map(select(.before | not))[:1]' <<<"$failures")" --argjson ran "$ran" --arg head "$head" \
  --arg started "$started" --arg task "$task" --argjson round "$(field '.work[$task].round')" --argjson architecture "$(field '.commands.architecture != null')" \
  -f "$here/run-tests.jq" > "$work/report.json"
printf '%s\n' "$failures" > "$work/failures.json"
jq --slurpfile failures "$work/failures.json" '.failures = $failures[0]' "$work/report.json" > "$work/full.json"
run=$(bash "$here/report.sh" "$issue" "$task" run-tests "$work/full.json")

# Its own findings, by the test they name. One that fails again keeps its number, and one that passes is fixed.
record=$(read_record "$issue")
own=$(jq -c --arg task "$task" -f "$here/own-findings.jq" <<<"$record")
while IFS=$'\t' read -r position number; do
  jq -n --argjson run "$run" --arg item "failure-$position" --argjson number "$number" '{run: $run, item: $item, number: $number}' > "$work/finding.json"
  bash "$here/findings.sh" add "$issue" "$work/finding.json" >/dev/null
done < <(jq -r '.add[] | @tsv' <<<"$own" | tr -d '\r')
for number in $(jq -r '.close[]' <<<"$own" | tr -d '\r'); do
  bash "$here/findings.sh" close "$issue" "$number" fixed "$run" "The test passes on $head."
done

jq -r '.[] | if .before then "Failed before the story: \(.test)" else "Failed: \(.test)" end' <<<"$failures" | tr -d '\r'
jq -e 'all(.before)' >/dev/null <<<"$failures"
