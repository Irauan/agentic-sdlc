#!/usr/bin/env bash
# Take in the report that an agent left, and say what starts next: receive.sh <issue> <task or all> <node> [tokens used].
# Records the report, locks its tests, closes the findings that it says are gone, and records its fails as findings. Then it prints
# the answer of next.sh. When a fail can be a problem that another node already found, it prints both instead, for the session to decide.
# Exits 1 when the report is refused, with its problems, for the same agent to correct.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 3 || ( $# == 4 && $4 =~ ^[0-9]+$ ) ]] || stop "Usage: receive.sh <issue> <task or all> <node> [tokens]"
issue=$1 task=$2 node=$3
record=$(read_record "$issue")
dir=$(record_dir "$issue")
round=$(jq -r --arg task "$task" --arg node "$node" '.work[$task].active[]? | select(.node == $node) | .round' <<<"$record" | tr -d '\r')
[[ -n $round ]] || stop "The node $node of task $task is not running."
file=$dir/nodes/$task-$round-$node.json
[[ -f $file ]] || stop "The agent left no report in $file."
if [[ -n ${4:-} ]] && jq --argjson tokens "$4" '.tokens = $tokens' "$file" > "$file.new" 2>/dev/null; then mv -f "$file.new" "$file"; fi
bash "$here/report.sh" "$issue" "$task" "$node" "$file" check >/dev/null || exit 1
run=$(bash "$here/report.sh" "$issue" "$task" "$node" "$file")

work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
if [[ $(jq '.lock != null' "$file" | tr -d '\r') == true ]]; then jq .lock "$file" > "$work/lock.json"; bash "$here/lock.sh" "$issue" "$task" "$work/lock.json"; fi

# Only a test agent changes a locked test. What a build did to one is undone, and the tests then run on the result.
if [[ $node == build ]] && changed=$(bash "$here/check-lock.sh" "$issue" "$task"); then :; elif [[ $node == build ]]; then
  worktree=$(jq -r --arg task "$task" '.work[$task].worktree // empty' <<<"$record" | tr -d '\r')
  while IFS=$'\t' read -r path commit hash; do
    if [[ $hash == deleted ]]; then git -C "$worktree" rm -q -f --ignore-unmatch -- "$path"; else git -C "$worktree" checkout -q "$commit" -- "$path"; fi
  done < <(jq -r --arg task "$task" '[.locks[] | select($task == "all" or (.task | tostring) == $task) | .commit as $commit | .files[] + {commit: $commit}]
    | reduce .[] as $file ({}; .[$file.path] = $file) | .[] | [.path, .commit, .hash // "deleted"] | @tsv' <<<"$record" | tr -d '\r')
  git -C "$worktree" diff --cached --quiet || git -C "$worktree" commit -q -m "test: restore the locked tests"
  echo "The build changed what is locked, and it was undone:"$'\n'"$changed" >&2
  bash "$here/check-lock.sh" "$issue" "$task" >&2 || stop "The lock still does not match. Look at the branch of task $task."
fi

while IFS=$'\t' read -r number status evidence; do
  bash "$here/findings.sh" close "$issue" "$number" "$status" "$run" "$(base64 -d <<<"$evidence")"
done < <(jq -r '.closed[]? | [.finding, .status, (.evidence | @base64)] | @tsv' "$file" | tr -d '\r')

# A fail in the same place as an open finding that breaks the same thing is that finding. When only the place differs, and another
# node found it in this round, someone has to read both.
unsure= skip='[]'
while true; do
  found=$(read_record "$issue" | jq -c --argjson run "$run" --arg task "$task" --argjson skip "$skip" "$same_fails"'
    (.runs[] | select(.number == $run)) as $r
    | first($r.checklist[] | select(.result == "fail" and .finding == null) | .item | select(IN($skip[]) | not)) as $item
    | ($r | same_fails($item)) as $fails
    | [.findings[] | select(.status == "" and (.found.task | tostring) == $task and (.breaks | IN($fails[].breaks)))] as $alike
    | {item: $item, items: [$fails[].item], number: (first($fails[].known | numbers) // first($alike[] | select(.place == $fails[0].place) | .number) // null),
       alike: [$alike[] | select(.found.round == $r.round and .found.run != $run) | "  - Finding \(.number), in \(.place): \(.problem)"],
       fail: "- \([$fails[].item] | join(", ")), in \($fails[0].place): \($fails[0].problem)"}')
  [[ -n $found ]] || break
  item=$(jq -r .item <<<"$found" | tr -d '\r')
  if [[ $(jq '.number == null and .alike != []' <<<"$found" | tr -d '\r') == true ]]; then
    unsure+=$(jq -r '.fail, .alike[]' <<<"$found" | tr -d '\r')$'\n'"  Record it with: bash \"$here/record-fail.sh\" $issue $run $item <the number of the finding when it is the same problem, or new>"$'\n'
    skip=$(jq -c --argjson skip "$skip" '$skip + .items' <<<"$found")
  else
    bash "$here/record-fail.sh" "$issue" "$run" "$item" "$(jq -r '.number // "new"' <<<"$found" | tr -d '\r')" >/dev/null
  fi
done
if [[ -n $unsure ]]; then
  printf '%s\n' "These fails can be problems that were already found:" "$unsure" "Then go on with: bash \"$here/next.sh\" $issue $task"
  exit 0
fi
bash "$here/next.sh" "$issue" "$task"
