#!/usr/bin/env bash
# Start the record of a run: start.sh <issue> <spec file> <design file> <feature branch> [slots, 1 to 3].
# Run it in the repository. Exits 1 and changes nothing when the issue already has a run or the design cannot be read.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 4 || $# == 5 ]] || stop "Usage: start.sh <issue> <spec file> <design file> <feature branch> [slots]"
issue=$1 spec=$2 design=$3 branch=$4 slots=${5:-3}
[[ $issue =~ ^[1-9][0-9]*$ ]] || stop "\"$issue\" is not the number of an issue."
[[ $slots =~ ^[1-3]$ ]] || stop "The slots go from 1 to 3, not \"$slots\"."
git check-ref-format --branch "$branch" >/dev/null 2>&1 || stop "\"$branch\" is not a valid branch name."
[[ -n ${CLAUDE_CODE_SESSION_ID:-} ]] || stop "CLAUDE_CODE_SESSION_ID is not set, so the run cannot be tied to a session."

dir=$(record_dir "$issue")
old=
if [[ -f $dir/build.json ]]; then
  old=$(read_record "$issue" | jq -r 'if .ended then .started_at | gsub(":"; "") else empty end' | tr -d '\r')
  [[ -n $old ]] || stop "Issue $issue already has a run in $dir."
fi
plan=$(bash "$here/../design-tasks.sh" "$spec" "$design") || stop "$plan"

# A repository that was cloned empty does not know its default branch.
git rev-parse -q --verify origin/HEAD >/dev/null || git remote set-head origin --auto >/dev/null 2>&1 || true
main=$(git rev-parse -q --verify origin/HEAD || git rev-parse HEAD)
# A returned issue keeps its branch, so the new run starts where that branch left the default one.
base=$main
for ref in "refs/heads/$branch" "refs/remotes/origin/$branch"; do
  if git rev-parse -q --verify "$ref" >/dev/null; then base=$(git merge-base "$main" "$ref"); break; fi
done

# Agents commit with no one at the keyboard. Signing that needs the user, such as a locked 1Password, would leave each one waiting.
if [[ $(git config --type=bool commit.gpgsign) == true ]]; then
  git commit-tree -S 'HEAD^{tree}' -m "chore: check that commits can be signed" </dev/null >/dev/null 2>&1 \
    || stop "Git signs the commits of this repository, and it could not sign one now. Unlock what keeps the key, such as 1Password, and start again."
fi

data=$(jq --argjson issue "$issue" --arg session "$CLAUDE_CODE_SESSION_ID" --arg now "$(date -u +%FT%TZ)" \
  --argjson slots "$slots" --arg branch "$branch" --arg base "$base" '
  def waiting($branch): {state: "waiting", step: null, round: 0, counted_from: 1, branch: $branch, worktree: null, active: [], passed: null, joined: null};
  . as $plan
  | {issue: $issue, session: $session, started_at: $now, updated_at: $now, ended: null, slots: $slots,
     branch: $branch, base: $base, pull_request: null, commands: $plan.commands, tasks_md_hash: null, tasks: $plan.tasks,
     work: ([if ($plan.tasks | length) > 1 then $plan.tasks[].number | {key: tostring, value: waiting("\($branch)-task-\(.)")} else empty end,
       {key: "all", value: waiting($branch)}] | from_entries),
     locks: [], runs: [], findings: [], questions: []}' <<<"$plan")

exclude="$(git rev-parse --path-format=absolute --git-common-dir)/info/exclude"
mkdir -p "$dir" "$(dirname "$exclude")"
grep -qxF '.worktrees/' "$exclude" 2>/dev/null || echo '.worktrees/' >> "$exclude"
[[ -z $old ]] || mv "$dir/build.json" "$dir/build-$old.json"
cp "$spec" "$dir/spec.md"
cp "$design" "$dir/design.md"
save_record "$issue" "$data"
echo "$dir"
