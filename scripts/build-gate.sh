#!/usr/bin/env bash
# Stop hook: keep the session of a build loop going while there is something to do, and say what. The turn can end when no run of
# this session is in progress, or when all that is left is to wait for an agent or for the user. docs/build.md describes the run.
set -euo pipefail
input=$(cat)
get() { jq -r "$1" <<<"$input" | tr -d '\r'; }
session=$(get '.session_id // empty')
cd "$(get '.cwd // empty')" 2>/dev/null || cd "${CLAUDE_PROJECT_DIR:-.}"
common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || exit 0
scripts=$(cd "$(dirname "$0")/build" && pwd)
source "$scripts/record.sh"

issue=
for file in "$(dirname "$common")"/.worktrees/build-*/build.json; do
  [[ -n $session && -f $file ]] || continue
  issue=$(jq -r --arg session "$session" 'select(.session == $session and .ended == null) | .issue' "$file" | tr -d '\r')
  [[ -z $issue ]] || break
done
[[ -n $issue ]] || exit 0

bash "$scripts/render.sh" "$issue"
record=$(read_record "$issue")
todo=$(bash "$scripts/complete.sh" "$issue" 2>&1) && todo= || todo="The record is not complete:"$'\n'"$todo"
say() { todo+=${todo:+$'\n'}$1; }

# What each task waits for. An agent that Claude Code no longer lists, and that left no report, is lost.
while IFS=$'\t' read -r kind task node; do
  ! tests_running "$issue" "$task" || continue
  case $kind in
    lost) say "The agent of $node, for task $task, is not running and its report was not recorded. If it answered, record the report with: bash \"$scripts/report.sh\" $issue $task $node <report file>. If not: bash \"$scripts/next.sh\" $issue $task lost $node" ;;
    check)
      verdict=$(bash "$scripts/verdict.sh" "$issue" "$task") || true
      say "Task $task was checked, and the verdict is $verdict"$'\n'"Go on with: bash \"$scripts/next.sh\" $issue $task" ;;
    next) say "Task $task goes on with: bash \"$scripts/next.sh\" $issue $task" ;;
    join) say "Task $task passed. Join it with: bash \"$scripts/join.sh\" $issue $task" ;;
    finish) say "The whole issue passed. Open its pull request and end the run." ;;
  esac
done < <(jq -r --argjson input "$(jq '{agents: (if has("background_tasks") then [.background_tasks[]? | select(.status | IN("completed", "failed", "killed", "stopped") | not) | .description] else null end)}' <<<"$input")" '
  . as $run | (.tasks | length == 1) as $single
  | .work | to_entries[] | .key as $task | .value as $work
  | [$run.questions[] | select((.task | tostring) == $task)] as $questions
  | if $work.active != [] then
      $work.active[] | select($input.agents != null and (.agent | IN($input.agents[]) | not)) | ["lost", $task, .node]
    elif $work.state == "running" then [(if $work.step == "check" then "check" else "next" end), $task, ""]
    elif $work.state == "passed" then [(if $task == "all" then "finish" else "join" end), $task, ""]
    elif $task != "all" then empty
    elif $work.state == "waiting" and ($single or all($run.work | to_entries[] | select(.key != "all"); .value.state == "joined")) then ["next", $task, ""]
    elif $work.state == "asking" and all($questions[]; .answer != null) then ["next", $task, ""]
    else empty end
  | @tsv' <<<"$record" | tr -d '\r')
ready=$(bash "$scripts/slots.sh" "$issue" | paste -sd ' ')
[[ -z $ready ]] || say "These tasks can start now, each in the worktree that bash \"$scripts/worktree.sh\" $issue <task> prints, with bash \"$scripts/next.sh\" $issue <task>: $ready"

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
