#!/usr/bin/env bash
# Record what the user answered: answer.sh <issue> <question> <answer>. The task can then go on: next.sh gives the answer to the
# agents. After a loop that was stopped, the answer lets it go on, and the rounds up to now no longer count.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/record.sh"
[[ $# == 3 && $2 =~ ^[0-9]+$ && $3 =~ [^[:space:]] ]] || stop "Usage: answer.sh <issue> <question> <answer>"
hold_record "$1"
record=$(read_record "$1")
jq -e --argjson number "$2" 'any(.questions[]; .number == $number and .answer == null)' >/dev/null <<<"$record" || stop "No question $2 waits for an answer."
save_record "$1" "$(jq --argjson number "$2" --arg answer "$3" '
  first(.questions[] | select(.number == $number)) as $question | ($question.task | tostring) as $task
  | (.questions[] | select(.number == $number)).answer = $answer
  | if $question.kind == "stopped" then .work[$task] |= (.counted_from = .round + 1) else . end' <<<"$record")"
