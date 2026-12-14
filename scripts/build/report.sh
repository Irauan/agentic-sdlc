#!/usr/bin/env bash
# Record what a node answered: report.sh <issue> <task or all> <node> <report file> [check].
# docs/build.md describes the report. Prints the number of the run, or each problem of the report and exits 1 without changing the record.
# With "check", it records nothing, and also looks at what the agent left in the worktree and at its lock. An agent checks its own
# report with it, and receive.sh does it again.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 4 || ( $# == 5 && $5 == check ) ]] || stop "Usage: report.sh <issue> <task or all> <node> <report file> [check]"
issue=$1 task=$2 node=$3
hold_record "$issue"
record=$(read_record "$issue")
head=$(task_head "$record" "$task")
items=$(bash "$here/checklist.sh" "$issue" "$task" "$node")
report=$(jq -ce 'if type == "object" then . else empty end' "$4" 2>/dev/null) || stop "- The report is not a JSON object."

# The commits that the report names and that do not exist.
unknown=$(jq -r '[.commit, (.checklist?, .failures? | arrays | .[] | .since?)] | unique[] | strings' <<<"$report" | tr -d '\r' | while read -r c; do
  [[ $c =~ ^[0-9a-f]{40}$ ]] && git cat-file -e "$c^{commit}" 2>/dev/null || echo "$c"
done | jq -Rn '[inputs | sub("\r$"; "")]')

# What the work left in the worktree, and what is wrong with the lock. A copy of verification is not looked at, since it is thrown away.
left=
checking=$([[ -z ${5:-} || $(jq -r .result <<<"$report" | tr -d '\r') == decision ]] || echo yes)
worktree=$(jq -r --arg task "$task" '.work[$task].worktree // empty' <<<"$record" | tr -d '\r')
if [[ -n $checking && $node =~ ^(test|build|review)$ && -n $worktree ]]; then
  left=$(git -C "$worktree" status --porcelain | sed 's/^/The worktree has a change that is not committed: /')
fi
if [[ -n $checking && $node == test ]]; then
  lock=$(mktemp); jq '.lock' <<<"$report" > "$lock"
  if [[ $(jq '.lock != null' <<<"$report" | tr -d '\r') == true ]]; then
    problems=$(bash "$here/lock.sh" "$issue" "$task" "$lock" check 2>&1) || left+=$'\n'$(sed 's/^/The lock: /' <<<"$problems")
  fi
  # A locked test that changed has to be in the new lock.
  changed=$(bash "$here/check-lock.sh" "$issue" "$task" 2>&1) || while IFS= read -r line; do
    [[ $line == *": the locked test "* ]] && jq -e --arg path "${line%: the locked test *}" 'type == "object" and (.files | index([$path]) != null)' "$lock" >/dev/null || left+=$'\n'"$line The lock of the report does not have it."
  done <<<"$changed"
  rm -f "$lock"
fi
left=$(jq -Rn '[inputs | sub("\r$"; "") | select(. != "")]' <<<"$left")

result=$(printf '%s\n' "$record" "$items" "$report" "$unknown" "$left" | jq -s -f "$here/report.jq" --arg task "$task" --arg node "$node" --arg head "$head" --arg now "$(date -u +%FT%TZ)")

if jq -e 'has("problems")' >/dev/null <<<"$result"; then jq -r '.problems[] | "- \(.)"' <<<"$result" | tr -d '\r' >&2; exit 1; fi
if [[ -n ${5:-} ]]; then echo "The report is complete."; exit 0; fi
save_record "$issue" "$(jq .record <<<"$result")"
jq .number <<<"$result" | tr -d '\r'
