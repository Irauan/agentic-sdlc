#!/usr/bin/env bash
# PreToolUse hook (Bash, PowerShell): in a session with a run of the build loop, agents included, block `gh pr create` until the
# whole issue has a PASS on the current commit. Exit 2 blocks the command and shows stderr to Claude.
# shortcut: reads the command text, so it also blocks a command that only mentions `gh pr create`, and it does not see a pull request
# opened through `gh api` or another tool. Check it on GitHub if that happens.
opens_pr() { # opens_pr <command>: whether the command runs `gh pr create`
  local cmd=${1//$'\\\n'/ }; cmd=${cmd//$'`\n'/ } # join lines continued in Bash or PowerShell
  [[ $cmd =~ gh(\.exe)?[[:space:]]+pr([[:space:]]+(-R|--repo)[[:space:]=]*[^[:space:]]+)?[[:space:]]+(create|new)([^[:alnum:]_-]|$) ]]
}
[[ ${BASH_SOURCE[0]} == "$0" ]] || return 0 # sourced by its test: only the function above
set -euo pipefail
input=$(cat)
get() { jq -r "$1" <<<"$input" | tr -d '\r'; }
cmd=$(get '.tool_input.command // empty'); opens_pr "$cmd" || exit 0
cd "$(get '.cwd // empty')" 2>/dev/null || cd "${CLAUDE_PROJECT_DIR:-.}"
scripts=$(cd "$(dirname "$0")/build" && pwd)
source "$scripts/record.sh"
issue=$(session_run "$(get '.session_id // empty')")
[[ -n $issue ]] || exit 0
verdict=$(bash "$scripts/verdict.sh" "$issue" all 2>&1) && exit 0
printf 'Blocked: the pull request of issue %s opens only after the whole issue passes.\n%s\n' "$issue" "$verdict" >&2
exit 2
