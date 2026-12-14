#!/usr/bin/env bash
# PreToolUse hook (Bash): block a gh command that gives an issue backlog:refined unless its type is Feature or Bug and
# its spec.md passes check-refined.sh, and comment the problems on the issue. Exit 2 blocks the command and shows stderr to Claude.
# shortcut: reads the command text, so only `gh issue edit`/`gh issue create` through Bash are gated; GitHub's web UI
# and other tools are not. Upgrade to a GitHub Action if labels are set outside Claude Code.
set -euo pipefail
cmd=$(jq -r '.tool_input.command // empty')
# A heredoc's body is text that a file or a program receives, not a command, unless a shell reads it: drop it.
# shortcut: one heredoc per line, and PowerShell here-strings are kept; extend if a false block comes from them.
cmd=$(awk '
  d != "" { l = $0; if (tabs) sub(/^\t+/, "", l); if (l == d) d = ""; next }
  { print }
  match($0, /(^|[^<])<<-?[ \t]*["'\'']?[A-Za-z_][A-Za-z0-9_]*/) && $0 !~ /(^|[^[:alnum:]_.\/-])(ba|z)?sh([ \t]+-[[:alnum:]]+)*[ \t]*<</ {
    d = substr($0, RSTART, RLENGTH); tabs = d ~ /<<-/; sub(/^.*<<-?[ \t]*["'\'']?/, "", d)
  }' <<<"$cmd")
[[ $cmd == *"backlog:refined"* && $cmd == *"gh issue"* ]] || exit 0
# Only a label flag's value counts, not text that mentions the label; a variable in the value counts, as it may hold it.
flag='(^|[[:space:]])(--(add-)?label|-l)[[:space:]=\`]*'
quoted_or_bare="(\"[^\"]*\"|'[^']*'|[^[:space:]\"'])*"
holds_label="(\"[^\"]*(backlog:refined|[$])|'[^']*backlog:refined|backlog:refined|[$])"
[[ $cmd =~ $flag$quoted_or_bare$holds_label ]] || exit 0
here=$(dirname "$0")

if [[ $cmd =~ gh[[:space:]]+issue[[:space:]]+create ]]; then
  echo "Create the issue and its spec.md first, then add backlog:refined with gh issue edit, so the hook can check the document." >&2
  exit 2
fi
any_edit='gh[[:space:]]+issue([[:space:]]+(-R|--repo)[[:space:]=]*[^[:space:]]+)?[[:space:]]+edit([[:space:]]|$)'
line=${cmd//$'\r'/}; line=${line//$'\\\n'/ }; line=${line//$'`\n'/ } # join lines continued in Bash or PowerShell
[[ $line =~ $any_edit ]] || exit 0
# One edit, one issue right after `edit`, then only flags, each with at most one value, up to the end of the command.
# shortcut: a number after a flag that takes no value, such as --remove-milestone, passes as its value; list those
# flags here if that happens.
value="([^][:space:]\"';&|<>()]|\"([^\"\\\\]|\\\\.)*\"|'[^']*')+"
one_edit="gh[[:space:]]+issue[[:space:]]+edit[[:blank:]]+($value)(([[:blank:]]+-[^][:space:]\"'=;&|<>()]+([[:blank:]=]+$value)?)*)[[:blank:]]*([0-9]*[<>]|[;&|)]|"$'\n'"|$)"
if [[ $line =~ $any_edit.*$any_edit || ! $line =~ $one_edit || ${BASH_REMATCH[1]} == -* ]]; then
  echo "Add backlog:refined to one issue per command, with its number right after \`gh issue edit\` and flags such as -R after the number, so the hook can check the issue's spec.md." >&2
  exit 2
fi
issue=${BASH_REMATCH[1]//[\"\']/}; flags=${BASH_REMATCH[4]}
repo=()
[[ $flags =~ [[:space:]](-R|--repo)[[:space:]=]*([^[:space:]]+) ]] && repo=(--repo "${BASH_REMATCH[2]//[\"\']/}")
# The hook runs before the command, so it would check the type or the document as it was before the write.
if [[ $flags =~ [[:space:]]--(remove-)?type([[:space:]=]|$) ]]; then
  echo "Set the issue's type and add backlog:refined in separate commands, so the hook checks the type on GitHub." >&2
  exit 2
fi
if [[ $cmd =~ gh[[:space:]]+issue[[:space:]]+artifact[[:space:]]+(create|new|edit|delete)[[:space:]] ]]; then
  echo "Write spec.md and add backlog:refined in separate commands, so the hook checks the document on GitHub." >&2
  exit 2
fi

info=$(gh issue view "$issue" "${repo[@]}" --json issueType,labels,state) || { echo "Could not read issue $issue to check it; backlog:refined was not added." >&2; exit 2; }
# A closed issue is the parent of a split: it gets no spec.md, and no step pulls it.
# shortcut: one reopened later keeps the label unchecked; check for sub-issues if that happens.
if jq -e '.state == "CLOSED"' <<<"$info" >/dev/null; then exit 0; fi
playbook=$(jq -r '{Feature: "feature", Bug: "bug"}[.issueType.name // ""] // empty' <<<"$info")
docs=$(gh issue artifact list "$issue" "${repo[@]}" --json name,body) && jq -e 'type == "array"' <<<"$docs" >/dev/null 2>&1 || {
  echo "Could not read the documents of issue $issue, which needs GitHub CLI 2.103.0 or later; backlog:refined was not added." >&2; exit 2; }
specs=$(jq '[.[] | select(.name == "spec.md")]' <<<"$docs")
problems=$(jq -r 'if length == 0 then "- The issue has no document named spec.md." elif length > 1 then "- The issue has \(length) documents named spec.md; keep only one." else empty end' <<<"$specs")
if [[ -z $playbook ]]; then
  # Without a playbook the required sections are unknown, so the structure is not checked.
  no_type=$(jq -r '"- The issue has " + (if .issueType then "the type `\(.issueType.name)`" else "no type" end) + "; it needs `Feature` or `Bug`."
    + (if any(.labels[].name; startswith("playbook:")) then " It still has a `playbook:` label: run the plugin'"'"'s setup skill (`/agentic-sdlc:setup`) to migrate the repository." else "" end)' <<<"$info")
  problems=${problems:+$problems$'\n'}$no_type
elif [[ -z $problems ]] && problems=$(jq -r '.[0].body' <<<"$specs" | bash "$here/check-refined.sh" "$playbook"); then exit 0; fi

comment="The issue needs the type \`Feature\` or \`Bug\` and one \`spec.md\` in the refined format ([docs/refinement.md](https://github.com/Irauan/agentic-sdlc/blob/main/docs/refinement.md)), so \`backlog:refined\` was not added:

$problems"
last=$(gh issue view "$issue" "${repo[@]}" --json comments -q '.comments[-1].body // ""') || last=
[[ $(tr -d '\r' <<<"$last") == "$comment" ]] || gh issue comment "$issue" "${repo[@]}" --body "$comment" >/dev/null || true
printf 'Blocked: issue %s is not ready for backlog:refined.\n%s\n' "$issue" "$problems" >&2
exit 2
