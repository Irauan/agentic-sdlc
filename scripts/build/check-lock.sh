#!/usr/bin/env bash
# Check that the locked tests did not change: check-lock.sh <issue> <task or all>.
# Prints each locked file or manual check that changed, and exits 1 when there is any. Reads the branch's last commit and,
# when there is a worktree, the files in it. With "all", it checks every lock of the issue on the feature branch.
# The shell gathers the facts from git, and check-lock.jq decides what changed.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 2 ]] || stop "Usage: check-lock.sh <issue> <task or all>"
issue=$1 task=$2
record=$(read_record "$issue")
head=$(task_head "$record" "$task")
worktree=$(jq -r --arg task "$task" '.work[$task].worktree // empty' <<<"$record" | tr -d '\r')
facts=()
# Sets $hash to the hash of a file at a commit, or to "deleted" when the commit does not have it.
hash_at() { hash=$(git show "$1:$2" 2>/dev/null | text_hash) || hash=deleted; }

# Each lock, with its commit and manual checks, then each file, with the newest lock that has it.
while IFS=$'\t' read -r kind commit recorded rest; do
  if [[ $kind == lock ]]; then
    checks_hash=$recorded recorded=$rest
    if ! git merge-base --is-ancestor "$commit" "$head" 2>/dev/null; then facts+=("lock"$'\t'"$commit"$'\t'"no"); continue; fi
    real=$(commit_checks "$commit")
    facts+=("lock"$'\t'"$commit"$'\t'"yes"$'\t'"$checks_hash"$'\t'"$(printf '%s' "$real" | text_hash)"$'\t'"$recorded"$'\t'"$(printf '%s' "$real" | base64 -w0)")
    continue
  fi
  path=$rest
  hash_at "$commit" "$path"; locked=$hash
  hash_at "$head" "$path"; now=$hash
  # The worktree only matters while the branch has the locked file, so it is read only then.
  inside=
  if [[ $now == "$locked" && -n $worktree ]]; then
    inside=deleted
    if [[ -f $worktree/$path ]]; then inside=$(text_hash < "$worktree/$path"); fi
  fi
  facts+=("file"$'\t'"$path"$'\t'"$recorded"$'\t'"$commit"$'\t'"$locked"$'\t'"$now"$'\t'"$inside")
done < <(jq -r --arg task "$task" '[.locks[] | select($task == "all" or (.task | tostring) == $task)]
  | (.[] | ["lock", .commit, .checks_hash, (.checks | join("\n") | @base64)] | @tsv),
    ([.[] | .commit as $commit | .files[] + {commit: $commit}] | reduce .[] as $file ({}; .[$file.path] = $file) | .[] | ["file", .commit, .hash // "deleted", .path] | @tsv)' \
  <<<"$record" | tr -d '\r')

(( ${#facts[@]} )) || exit 0
changes=$(printf '%s\n' "${facts[@]}" | jq -rnR -f "$here/check-lock.jq" | tr -d '\r')
[[ -z $changes ]] || { echo "$changes"; exit 1; }
