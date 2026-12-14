#!/usr/bin/env bash
# Print the items that a node must answer, as JSON: checklist.sh <issue> <task or all> <node>.
# Each has its identifier and what it asks: [{item, asks}]. docs/build.md describes them.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 3 ]] || stop "Usage: checklist.sh <issue> <task or all> <node>"
issue=$1 task=$2 node=$3
[[ $node =~ ^(test|build|run-tests|verify|review)$ ]] || stop "\"$node\" is not a node."
record=$(read_record "$issue")
head=$(task_head "$record" "$task")

files='[]'
if [[ $node == review ]]; then
  # A task is compared with the feature branch, and the whole issue with the default branch.
  into=$(git rev-parse -q --verify origin/HEAD || jq -r .base <<<"$record" | tr -d '\r')
  [[ $task == all ]] || into=$(task_head "$record" all)
  files=$(git -c core.quotePath=false diff --name-only --no-renames "$(git merge-base "$into" "$head")" "$head" | jq -Rn '[inputs | sub("\r$"; "")]')
fi

{ printf '%s\n' "$record" "$files"; } | jq -s -f "$here/checklist.jq" --arg task "$task" --arg node "$node" \
  --rawfile principles "$here/../../docs/engineering-principles.md" --rawfile done "$here/../../docs/definition-of-done.md" | jq -s .
