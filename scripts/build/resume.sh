#!/usr/bin/env bash
# Continue an interrupted run in the current session: resume.sh <issue>. Every task goes on from its last recorded step.
# Exits 1 and changes nothing when this machine has no run of the issue, or when it ended: start.sh then starts another.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 1 ]] || stop "Usage: resume.sh <issue>"
[[ -n ${CLAUDE_CODE_SESSION_ID:-} ]] || stop "CLAUDE_CODE_SESSION_ID is not set, so the run cannot be tied to a session."
hold_record "$1"
record=$(read_record "$1")
[[ $(jq '.ended == null' <<<"$record" | tr -d '\r') == true ]] || stop "The run of issue $1 ended."
save_record "$1" "$(jq --arg session "$CLAUDE_CODE_SESSION_ID" '.session = $session' <<<"$record")"
release_record "$1"
jq -r --arg here "$here" '.issue as $issue
  | (.work | to_entries[] | select(.value.active == [] and (.value.state | IN("running", "asking", "passed"))) | "Go on with: bash \"\($here)/next.sh\" \($issue) \(.key)"),
    (.work | to_entries[] | .key as $task | .value.active[]
      | "The agent of \(.node), for task \($task), ended with the session that started it. Take in its report if it left a complete one: bash \"\($here)/receive.sh\" \($issue) \($task) \(.node). Otherwise: bash \"\($here)/next.sh\" \($issue) \($task) lost \(.node)")' <<<"$record" | tr -d '\r'
