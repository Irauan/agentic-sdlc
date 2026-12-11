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

{ printf '%s\n' "$record" "$files"; } | jq -s --arg task "$task" --arg node "$node" \
  --rawfile principles "$here/../../docs/engineering-principles.md" --rawfile done "$here/../../docs/definition-of-done.md" '
  .[0] as $run | .[1] as $files
  | ($run.tasks | length == 1) as $single
  | [$run.tasks[] | select($task == "all" or (.number | tostring) == $task)] as $tasks
  | [$tasks[].checks[]] as $checks
  | def cited($kind): $checks[].citation | select(. != null and .kind == $kind) | {item: "\(.kind)-\(.id)", asks: "\(.name): \(.text)"};
    def plain: [$checks[] | select(.citation == null) | .text] | to_entries[] | {item: "check-\(.key + 1)", asks: .value};
    def manual: ($tasks | map(.number | tostring)) + ["all"] | unique[] | select($task == "all" or . == $task) as $of
      | ([$run.locks[] | select((.task | tostring) == $of)] | last // {checks: []}).checks | to_entries[]
      | {item: "manual-\($of).\(.key + 1)", asks: .value};
    def contributed: $tasks[].part_of[] | {item: "contribution-\(.id)", asks: "The change does not contradict it, and it can be incomplete. \(.name): \(.text)"};
    def principles: $principles | gsub("\r"; "") | split("\n")[] | select(test("^\\| P[0-9]+ \\|")) | split("|") | map(gsub("^ +| +$"; ""))
      | select(.[4] | test("review")) | {item: "principle-\(.[1])", asks: "\(.[2]). Broken when: \(.[3])"};
    def finished($numbers): select($task == "all") | $done | gsub("\r"; "") | split("\n")[] | capture("^(?<n>[0-9]+)\\. (?<text>.+)$")
      | select(.n | IN($numbers[])) | {item: "done-\(.n)", asks: .text};
    def locked: {item: "locked-tests", asks: "The locked tests of the task pass."};
  if $node == "test" then (if $task == "all" and ($single | not) then empty else cited("requirement"), cited("scenario"), plain end)
  elif $node == "build" then locked
  elif $node == "run-tests" then locked, finished(["1", "4"])
  elif $node == "verify" then (if $task == "all" then cited("requirement") else empty end), cited("scenario"), manual, finished(["2", "3"])
  else
    ($files[] | {item: "file-\(.)", asks: "The change to this file is right and belongs to the work."}),
    cited("requirement"), cited("scenario"),
    (if $task == "all" and ($single | not) then empty else plain end),
    (if $task == "all" and ($single | not) then empty else contributed end),
    principles,
    {item: "tests-prove", asks: "The locked tests really prove the requirements and scenarios, and would fail without the change."},
    {item: "conventions", asks: "The change follows the conventions of the repository."},
    (if $task == "all" then $tasks[] | {item: "task-\(.number)", asks: "Delivered, or its departure is recorded. \(.name): \(.result)"} else empty end),
    finished(["5", "6", "8"])
  end' | jq -s .
