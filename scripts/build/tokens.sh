#!/usr/bin/env bash
# Record how many tokens agents used: tokens.sh <agent> <tokens> [<agent> <tokens>...]. An agent is named by its description, as in
# "Issue 41, task 1, build, round 2". Claude Code says the number apart from the agent's message, so it can come before or after the
# report is taken in. Before, it waits in the entry of the running agent, and report.sh moves it to the run.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/record.sh"
[[ $# -ge 2 && $(( $# % 2 )) == 0 && $1 =~ ^Issue\ ([0-9]+), ]] || stop "Usage: tokens.sh <agent> <tokens> [<agent> <tokens>...]"
issue=${BASH_REMATCH[1]}
hold_record "$issue"
record=$(read_record "$issue")
while [[ $# -gt 0 ]]; do
  [[ $2 =~ ^[0-9]+$ && $1 =~ ^Issue\ $issue,\ task\ ([0-9]+|all),\ ([a-z-]+),\ round\ ([0-9]+)$ ]] || stop "\"$1\" with \"$2\" is not an agent of issue $issue and a number."
  # The last run, since a node that asked the user runs again in the same round. An agent that was lost has none.
  record=$(jq --arg task "${BASH_REMATCH[1]}" --arg node "${BASH_REMATCH[2]}" --argjson round "${BASH_REMATCH[3]}" --argjson tokens "$2" --arg agent "$1" '
    if any(.work[$task].active[]?; .agent == $agent) then (.work[$task].active[] | select(.agent == $agent)).tokens = $tokens else
    ([.runs[] | select((.task | tostring) == $task and .node == $node and .round == $round) | .number] | last) as $number
    | (.runs[] | select(.number == $number)).tokens = $tokens end' <<<"$record")
  shift 2
done
save_record "$issue" "$record"
