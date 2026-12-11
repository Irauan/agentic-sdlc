#!/usr/bin/env bash
# Check that the record has everything that the run should have recorded up to now: complete.sh <issue>.
# Prints what is missing, one per line, and exits 1 when there is anything. It asks nothing of the steps that a task did not finish.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 1 ]] || stop "Usage: complete.sh <issue>"
record=$(read_record "$1")
file=$(record_dir "$1")/build.md
[[ -f $file ]] || stop "- build.md does not exist."

missing=$(jq -r --rawfile text "$file" --rawfile format "$here/../../docs/build.md" '
  ($text | gsub("\r"; "") | split("\n")) as $lines
  # The sections and the fields are the ones of the template and of the example in docs/build.md.
  | ($format | gsub("\r"; "")) as $format
  | ($format | split("```markdown\n# Build of issue")[1] | split("\n```")[0] | split("\n") | map(select(startswith("## ")))) as $sections
  | ($format | split("```json\n")[1] | split("\n```")[0] | fromjson) as $example
  | . as $run
  | def lacks($what; $fields): . as $o | ($fields - keys)[] | "\($what) has no \"\(.)\".";
    def empty_in($what; $fields): . as $o | $fields[] | select($o[.] == null or $o[.] == "") | "\($what) has no \"\(.)\".";
  lacks("The run"; $example | keys),
  ($sections[] | . as $section | select($lines | index([$section]) == null) | "build.md has no section \"\($section[3:])\"."),
  (.runs[]? | . as $r | "Run \(.number)" as $what
    | select($lines | any(startswith("### \($what):")) | not) | "build.md does not have \($what | ascii_downcase)."),
  (.findings[]? | "Finding \(.number)" as $what | select($lines | any(startswith("### \($what):")) | not) | "build.md does not have \($what | ascii_downcase)."),
  (.runs[]? | "Run \(.number)" as $what
    | lacks($what; $example.runs[0] | keys), empty_in($what; ["task", "round", "node", "result", "from", "commit", "started_at", "ended_at"]),
      (.checklist[]? | "\($what), item \(.item)," as $what | empty_in($what; ["result", "evidence"])),
      (.departures[]? | empty_in("\($what), a departure,"; ["what", "why"])),
      (.missing[]? | empty_in("\($what), a thing missing from the brief,"; ["what", "where"]))),
  (.findings[]? | "Finding \(.number)" as $what
    | lacks($what; $example.findings[0] | keys),
      empty_in($what; ["problem", "evidence", "breaks", "place", "harm", "found", "introduced", "origin", "sent_to"]),
      (select(.status != "") | empty_in($what; ["status_run", "status_evidence"]))),
  (.locks // [] | to_entries[]? | .key as $at | .value | "The lock of task \(.task), commit \(.commit // "unknown" | tostring | .[:7])," as $what
    | lacks($what; $example.locks[0] | keys), empty_in($what; ["task", "commit", "checks_hash"]),
      (.files[]? | empty_in("\($what) a file,"; ["path"])),
      (.task as $task | select(any($run.locks[:$at][]; .task == $task)) | empty_in($what; ["reason", "supported_by"])),
      (.corrections[]? | empty_in("\($what) a correction,"; ["what", "old", "new"]))),
  # What each task has to have before the step it is in.
  (.work | to_entries[] | .key as $task | .value as $work | ($task == "all" and ($run.tasks | length) > 1) as $whole
    | [$run.runs[]? | select((.task | tostring) == $task and .result != "decision") | .node] as $ran
    | (if $task == "all" then "The whole issue" else "Task \($task)" end) as $what
    | {"build": ["test"], "run-tests": ["test", "build"], "check": ["test", "build", "run-tests"], "join": ["test", "build", "run-tests", "review"]} as $before
    | (if $work.state | IN("passed", "joined") then "join" else $work.step end) as $step
    | (($before[$step // ""] // []) - $ran - (if $whole then ["test", "build"] else [] end))[] | "\($what) has no run of \(.)."),
  (if .work.all.state == "passed" then
      ([.runs[] | select(.task == "all")] | reduce .[] as $r ({}; . + {($r.node): $r}) | [.[].checklist[].item]) as $items
      | ("1", "2", "3", "4", "5", "6", "8") | select("done-\(.)" | IN($items[]) | not) | "The definition of done has no evidence for item \(.)."
    else empty end)
  | "- \(.)"' <<<"$record" 2>&1 | tr -d '\r') || missing=${missing:-- The record cannot be read.}
pending=$(unrecorded "$record" | sed 's/^/- /')
[[ -z $missing$pending ]] || { printf '%s\n' "$missing" "$pending" | sed '/^$/d'; exit 1; }
