#!/usr/bin/env bash
# Print the numbers of the tasks to start now, one per line, which can be none: slots.sh <issue>.
# A task can start when a slot is free, what it needs has joined, and no task that is under way has a file in common with it.
# A stopped task whose question was answered comes first. An issue with a single task has none, since it only uses "all".
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/record.sh"
[[ $# == 1 ]] || stop "Usage: slots.sh <issue>"
read_record "$1" | jq -r '
  . as $run | .work as $work
  | def state: $work[.number | tostring].state;
    # The files of the design, and the ones that the build had to add.
    def paths: .number as $number | [.files[].path, ($run.runs[] | select(.task == $number) | .extra_files[])];
    def answered: .number as $number | [$run.questions[] | select(.task == $number)] | . != [] and all(.answer != null);
  if .ended != null or (.tasks | length) == 1 then empty else
    # One that waits for the user frees its slot and keeps its files.
    reduce ((.tasks[] | select(state == "asking" and answered)), (.tasks[] | select(state == "waiting"))) as $task (
      {free: ($run.slots - ([.tasks[] | select(state | IN("running", "passed"))] | length)),
       taken: [.tasks[] | select(state | IN("running", "passed", "asking")) | {number, path: paths[]}], start: []};
      ($task | paths) as $paths
      | if .free > 0 and all($task.needs[]; $work[tostring].state == "joined")
          and all(.taken[]; .number == $task.number or (.path | IN($paths[]) | not))
        then .free -= 1 | .start += [$task.number] | .taken += [$paths[] | {number: $task.number, path: .}] else . end)
    | .start[]
  end' | tr -d '\r'
