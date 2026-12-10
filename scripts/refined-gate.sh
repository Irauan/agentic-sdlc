#!/usr/bin/env bash
# PreToolUse hook (Bash): block a gh command that gives an issue backlog:refined unless its body passes check-refined.sh,
# and comment the problems on the issue. Exit 2 blocks the command and shows stderr to Claude.
# shortcut: reads the command text, so only `gh issue edit`/`gh issue create` through Bash are gated; GitHub's web UI
# and other tools are not. Upgrade to a GitHub Action if labels are set outside Claude Code.
set -euo pipefail
cmd=$(jq -r '.tool_input.command // empty')
[[ $cmd == *"backlog:refined"* && $cmd == *"gh issue"* ]] || exit 0
# Only a label flag's value counts, not text that mentions the label; a variable in the value counts, as it may hold it.
flag='(^|[[:space:]])(--(add-)?label|-l)[[:space:]=\`]*'
quoted_or_bare="(\"[^\"]*\"|'[^']*'|[^[:space:]\"'])*"
holds_label="(\"[^\"]*(backlog:refined|[$])|'[^']*backlog:refined|backlog:refined|[$])"
[[ $cmd =~ $flag$quoted_or_bare$holds_label ]] || exit 0
here=$(dirname "$0")

if [[ $cmd =~ gh[[:space:]]+issue[[:space:]]+create ]]; then
  echo "Create the issue first, then add backlog:refined with gh issue edit, so the hook can check its body." >&2
  exit 2
fi
[[ $cmd =~ gh[[:space:]]+issue[[:space:]]+edit[[:space:]]+([^[:space:]-][^[:space:]]*) ]] || exit 0
issue=${BASH_REMATCH[1]}; issue=${issue//[\"\']/}
repo=()
[[ $cmd =~ (-R|--repo)[[:space:]=]+([^[:space:]]+) ]] && repo=(--repo "${BASH_REMATCH[2]//[\"\']/}")
if [[ $cmd =~ (--body|--body-file|-b|-F)[[:space:]=] ]]; then
  echo "Set the body and add backlog:refined in separate commands, so the hook checks the body on GitHub." >&2
  exit 2
fi

info=$(gh issue view "$issue" "${repo[@]}" --json body,labels,state) || { echo "Could not read issue $issue to check its body; backlog:refined was not added." >&2; exit 2; }
# A closed issue is the parent of a split: it keeps its intake body, and no step pulls it.
# shortcut: one reopened later keeps the label unchecked; check for sub-issues if that happens.
if jq -e '.state == "CLOSED"' <<<"$info" >/dev/null; then exit 0; fi
playbook=$(jq -r '[.labels[].name | select(startswith("playbook:"))][0] // "" | sub("^playbook:"; "")' <<<"$info")
if problems=$(jq -r .body <<<"$info" | bash "$here/check-refined.sh" "$playbook"); then exit 0; fi

comment="The body does not follow the refined format ([docs/refinement.md](https://github.com/Irauan/agentic-sdlc/blob/main/docs/refinement.md)), so \`backlog:refined\` was not added:

$problems"
last=$(gh issue view "$issue" "${repo[@]}" --json comments -q '.comments[-1].body // ""')
[[ $(tr -d '\r' <<<"$last") == "$comment" ]] || gh issue comment "$issue" "${repo[@]}" --body "$comment" >/dev/null || true
printf 'Blocked: issue %s is not ready for backlog:refined.\n%s\n' "$issue" "$problems" >&2
exit 2
