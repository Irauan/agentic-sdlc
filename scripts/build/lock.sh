#!/usr/bin/env bash
# Lock the tests that a commit has: lock.sh <issue> <task or all> <lock file> [check]. docs/build.md describes the lock file.
# With "check", it only says whether the tests can be locked.
# Exits 1 and changes nothing when something is missing, such as the reason to lock a task again.
# The shell gathers the facts from git, and lock.jq decides.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 3 || ( $# == 4 && $4 == check ) ]] || stop "Usage: lock.sh <issue> <task or all> <lock file> [check]"
issue=$1 task=$2
[[ -n ${4:-} ]] || hold_record "$issue"
record=$(read_record "$issue")
head=$(task_head "$record" "$task")
lock=$(jq -ce 'if type == "object" and (.files | type == "array" and all(type == "string" and . != "")) then . else empty end' "$3" 2>/dev/null) \
  || stop "The lock file is not a JSON object with a list of files."

commit=$(jq -r '.commit // empty' <<<"$lock" | tr -d '\r')
[[ $commit =~ ^[0-9a-f]{40}$ ]] && git merge-base --is-ancestor "$commit" "$head" 2>/dev/null || stop "The commit \"$commit\" is not on the branch of task $task."
checks=$(commit_checks "$commit")

# Each path and its hash at the commit, empty when the commit does not have it.
files=()
while IFS= read -r path; do
  hash=$(git show "$commit:$path" 2>/dev/null | text_hash) || hash=
  files+=("$path" "$hash")
done < <(jq -r '.files[]' <<<"$lock" | tr -d '\r')

result=$(printf '%s\n' "$record" "$lock" | jq -cs -f "$here/lock.jq" --arg task "$task" --arg checks "$checks" \
  --arg checks_hash "$(printf '%s' "$checks" | text_hash)" --args ${files[@]+"${files[@]}"})
if [[ $result == '{"problems":'* ]]; then jq -r '.problems[]' <<<"$result" | tr -d '\r' >&2; exit 1; fi
[[ -n ${4:-} ]] || save_record "$issue" "$result"
