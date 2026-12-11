#!/usr/bin/env bash
# Print the absolute path of the worktree of a task, or of the feature branch with "all": worktree.sh <issue> <task or all>.
# Creates it, and its branch, when they do not exist: a task starts from the feature branch, and the feature branch from where the
# run started, unless the issue already has one here or on the remote.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/record.sh"
[[ $# == 2 ]] || stop "Usage: worktree.sh <issue> <task or all>"
issue=$1 task=$2
hold_record "$issue"
record=$(read_record "$issue")
get() { jq -r --arg task "$task" "$1" <<<"$record" | tr -d '\r'; }
branch=$(get '.work[$task].branch // empty')
[[ -n $branch ]] || stop "The run has no task \"$task\"."
path=$(record_dir "$issue")/$([[ $task == all ]] && echo feature || echo "task-$task")

from=$(get .base)
if [[ $task == all ]]; then
  if remote=$(git rev-parse -q --verify "refs/remotes/origin/$branch"); then from=$remote; fi
else
  from=$(task_head "$record" all)
  # The branch of an earlier run of the issue. What it left out of the feature branch is kept under another name.
  if [[ $(get '.work[$task].round') == 0 ]] && old=$(git rev-parse -q --verify "refs/heads/$branch") && [[ $old != "$from" ]]; then
    git worktree remove --force "$path" 2>/dev/null || true
    if git merge-base --is-ancestor "$old" "$from"; then git branch -q -D "$branch"
    else git branch -q -M "$branch" "$branch-$(git rev-parse --short "$old")"; fi
  fi
fi
git rev-parse -q --verify "refs/heads/$branch" >/dev/null || git branch -q --no-track "$branch" "$from"

git worktree prune
if [[ ! -e $path/.git ]]; then git worktree add -q "$path" "$branch" >&2; fi
[[ $(git -C "$path" symbolic-ref --short HEAD 2>/dev/null) == "$branch" ]] || stop "The worktree $path is not on the branch $branch."
[[ $(get '.work[$task].worktree') == "$path" ]] || save_record "$issue" "$(jq --arg task "$task" --arg path "$path" '.work[$task].worktree = $path' <<<"$record")"
echo "$path"
