#!/usr/bin/env bash
# Stop hook: keep the session of a build loop going while there is something to do, and say what. The turn can end when no run of
# this session is in progress, or when all that is left is to wait for an agent or for the user. docs/build.md describes the run.
set -euo pipefail
input=$(cat)
get() { jq -r "$1" <<<"$input" | tr -d '\r'; }
cd "$(get '.cwd // empty')" 2>/dev/null || cd "${CLAUDE_PROJECT_DIR:-.}"
scripts=$(cd "$(dirname "$0")/build" && pwd)
source "$scripts/record.sh"

issue=$(session_run "$(get '.session_id // empty')")
[[ -n $issue ]] || exit 0

bash "$scripts/render.sh" "$issue"
record=$(read_record "$issue")
todo=$(bash "$scripts/complete.sh" "$issue" 2>&1) && todo= || todo="The record is not complete:"$'\n'"$todo"
say() { todo+=${todo:+$'\n'}$1; }

# What each task waits for.
while IFS=$'\t' read -r kind task node; do
  ! tests_running "$issue" "$task" || continue
  case $kind in
    lost) say "The agent of $node, for task $task, is not running and its report was not recorded. If it answered, record the report with: bash \"$scripts/receive.sh\" $issue $task $node. If not: bash \"$scripts/next.sh\" $issue $task lost $node" ;;
    check)
      verdict=$(bash "$scripts/verdict.sh" "$issue" "$task") || true
      say "Task $task was checked, and the verdict is $verdict"$'\n'"Go on with: bash \"$scripts/next.sh\" $issue $task" ;;
    next) say "Task $task goes on with: bash \"$scripts/next.sh\" $issue $task" ;;
    join) say "Task $task passed. Join it with: bash \"$scripts/join.sh\" $issue $task" ;;
    finish) say "The whole issue passed. Open its pull request and end the run." ;;
  esac
done < <(jq -r --argjson hook "$input" -f "$(dirname "$0")/build-gate.jq" <<<"$record" | tr -d '\r')
ready=$(bash "$scripts/slots.sh" "$issue" | paste -sd ' ')
[[ -z $ready ]] || say "These tasks can start now, each with: bash \"$scripts/next.sh\" $issue <task>: $ready"

# The same reason again and again means that the session cannot do what it is told, so the user has to see it.
last=$(record_dir "$issue")/gate.txt
[[ -n $todo ]] || { rm -f "$last"; exit 0; }
times=1
if [[ -f $last && $(tail -n +2 "$last") == "$todo" ]]; then times=$(( $(head -1 "$last") + 1 )); fi
printf '%s\n%s\n' "$times" "$todo" > "$last"
if (( times > 5 )); then
  rm -f "$last"
  jq -n --arg todo "$todo" --arg issue "$issue" '{systemMessage: "The build loop of issue \($issue) is stuck, so it stopped. It was told five times:\n\($todo)"}'
else
  jq -n --arg todo "$todo" --arg issue "$issue" '{decision: "block", reason: "The build loop of issue \($issue) is not finished.\n\($todo)"}'
fi
