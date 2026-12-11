#!/usr/bin/env bash
# Merge a task that passed into the feature branch, and push that branch: join.sh <issue> <task>. One task joins at a time.
# On a conflict, it leaves the feature branch as it was, sends the task back to build, and exits 1.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 2 && $2 =~ ^[0-9]+$ ]] || stop "Usage: join.sh <issue> <task>"
issue=$1 task=$2
feature=$(bash "$here/worktree.sh" "$issue" all)
hold_record "$issue"
record=$(read_record "$issue")
get() { jq -r --arg task "$task" "$1" <<<"$record" | tr -d '\r'; }
head=$(task_head "$record" "$task")
[[ $(get '.work[$task] | .state == "passed" and .passed == "'"$head"'"') == true ]] || stop "Task $task did not pass on its last commit."
[[ -z $(git -C "$feature" status --porcelain --untracked-files=no) ]] || stop "The worktree $feature has changes that are not committed."

save() { # save <jq change>
  save_record "$issue" "$(jq --arg task "$task" --arg commit "$(git -C "$feature" rev-parse HEAD)" "$1" <<<"$record")"
  release_record "$issue"
  bash "$here/tasks.sh" "$issue" >&2
}
if ! out=$(git -C "$feature" merge --no-ff -m "chore: join task $task, $(get '.tasks[] | select((.number | tostring) == $task) | .name')" "$head" 2>&1); then
  files=$(git -C "$feature" diff --name-only --diff-filter=U)
  git -C "$feature" merge --abort 2>/dev/null || true
  # Without files in conflict, the merge failed for another reason, such as a hook, and building again would not help.
  [[ -n $files ]] || stop "Task $task could not join: $out"
  save '.work[$task] |= (.state = "running" | .step = "conflict" | .passed = null)'
  stop "Task $task conflicts with the feature branch in: $(paste -sd ' ' <<<"$files"). It goes back to build."
fi
save '.work[$task] |= (.state = "joined" | .joined = $commit)'
if git remote get-url origin >/dev/null 2>&1; then
  git push -q origin "refs/heads/$(get .branch)" || echo "Task $task joined, and the feature branch could not be pushed. The next join pushes it too." >&2
fi
