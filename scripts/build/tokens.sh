#!/usr/bin/env bash
# Record how many tokens agents used: tokens.sh <agent> <tokens> [<agent> <tokens>...]. An agent is named by its description, as in
# "Issue 41, task 1, build, round 2". Claude Code says the number after the agent's report arrives, so it is recorded on its own.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/record.sh"
[[ $# -ge 2 && $(( $# % 2 )) == 0 && $1 =~ ^Issue\ ([0-9]+), ]] || stop "Usage: tokens.sh <agent> <tokens> [<agent> <tokens>...]"
issue=${BASH_REMATCH[1]}
hold_record "$issue"
record=$(read_record "$issue")
while [[ $# -gt 0 ]]; do
  [[ $1 =~ ^Issue\ $issue,\ task\ ([0-9]+|all),\ ([a-z-]+),\ round\ ([0-9]+)$ && $2 =~ ^[0-9]+$ ]] || stop "\"$1\" with \"$2\" is not an agent of issue $issue and a number."
  # The last one, since a node that asked the user runs again in the same round. An agent that was lost has no run.
  record=$(jq --arg task "${BASH_REMATCH[1]}" --arg node "${BASH_REMATCH[2]}" --argjson round "${BASH_REMATCH[3]}" --argjson tokens "$2" '
    ([.runs[] | select((.task | tostring) == $task and .node == $node and .round == $round) | .number] | last) as $number
    | (.runs[] | select(.number == $number)).tokens = $tokens' <<<"$record")
  shift 2
done
save_record "$issue" "$record"
