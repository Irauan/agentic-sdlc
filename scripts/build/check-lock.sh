#!/usr/bin/env bash
# Check that the locked tests did not change: check-lock.sh <issue> <task or all>.
# Prints each locked file or manual check that changed, and exits 1 when there is any. Reads the branch's last commit and,
# when there is a worktree, the files in it. With "all", it checks every lock of the issue on the feature branch.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/record.sh"
[[ $# == 2 ]] || stop "Usage: check-lock.sh <issue> <task or all>"
issue=$1 task=$2
record=$(read_record "$issue")
head=$(task_head "$record" "$task")
worktree=$(jq -r --arg task "$task" '.work[$task].worktree // empty' <<<"$record" | tr -d '\r')
bad=0
changed() { echo "$1"; bad=1; }

# The manual checks and the commit of each lock.
while IFS=$'\t' read -r commit checks_hash recorded; do
  if ! git merge-base --is-ancestor "$commit" "$head" 2>/dev/null; then changed "The commit $commit, which locked the tests, is not on the branch any more."; continue; fi
  real=$(commit_checks "$commit")
  [[ $(printf '%s' "$real" | text_hash) == "$checks_hash" && $(base64 -d <<<"$recorded") == "$real" ]] || changed "The manual checks in the record are not the ones of commit $commit."
done < <(jq -r --arg task "$task" '.locks[] | select($task == "all" or (.task | tostring) == $task)
  | [.commit, .checks_hash, (.checks | join("\n") | @base64)] | @tsv' <<<"$record" | tr -d '\r')

# Each file, with the newest lock that has it.
while IFS=$'\t' read -r commit hash path; do
  locked=deleted
  if git cat-file -e "$commit:$path" 2>/dev/null; then locked=$(git show "$commit:$path" | text_hash); fi
  [[ $locked == "$hash" ]] || { changed "$path: the hash in the record is not the one of commit $commit."; }
  now=deleted
  if git cat-file -e "$head:$path" 2>/dev/null; then now=$(git show "$head:$path" | text_hash); fi
  if [[ $now == "$locked" && -n $worktree ]]; then
    now=deleted
    if [[ -f $worktree/$path ]]; then now=$(text_hash < "$worktree/$path"); fi
  fi
  if [[ $now == "$locked" ]]; then :
  elif [[ $now == deleted ]]; then changed "$path: the locked test was deleted or renamed."
  else changed "$path: the locked test changed."; fi
done < <(jq -r --arg task "$task" '[.locks[] | select($task == "all" or (.task | tostring) == $task) | .commit as $commit | .files[] + {commit: $commit}]
  | reduce .[] as $file ({}; .[$file.path] = $file) | .[] | [.commit, .hash // "deleted", .path] | @tsv' <<<"$record" | tr -d '\r')
exit $bad
