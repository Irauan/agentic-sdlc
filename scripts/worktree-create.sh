#!/usr/bin/env bash
# WorktreeCreate hook: create session worktrees in <repo>/.worktrees/<name> on branch <name>, with no branch prefix.
set -euo pipefail
input=$(cat)
name=$(jq -r .name <<<"$input")
cwd=$(jq -r .cwd <<<"$input")
root=$(dirname "$(git -C "$cwd" rev-parse --path-format=absolute --git-common-dir)")
exclude="$root/.git/info/exclude"
grep -qxF '.worktrees/' "$exclude" 2>/dev/null || echo '.worktrees/' >> "$exclude"
path="$root/.worktrees/$name"
base=$(git -C "$root" rev-parse -q --verify origin/HEAD || git -C "$root" rev-parse HEAD)
git -C "$root" worktree add -q -b "$name" "$path" "$base" >&2
echo "$path"
