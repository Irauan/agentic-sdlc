#!/usr/bin/env bash
# Write the progress list, tasks.md, from the data of the run: tasks.sh <issue>.
# When the file is not the one that this script last wrote, it says so first.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/record.sh"
[[ $# == 1 ]] || stop "Usage: tasks.sh <issue>"
hold_record "$1"
record=$(read_record "$1")
file=$(record_dir "$1")/tasks.md
written=$(jq -r '.tasks_md_hash // empty' <<<"$record" | tr -d '\r')
if [[ -n $written && $(text_hash 2>/dev/null < <(cat "$file" 2>/dev/null)) != "$written" ]]; then
  echo "tasks.md was changed by hand. Only this script writes it, so it was generated again."
fi
text=$(jq -r '
  {test: "testing", build: "building", "run-tests": "running tests", check: "verifying and reviewing", join: "joining", conflict: "solving a conflict"} as $steps
  | (.tasks | length == 1) as $single | .work as $work
  | "# Tasks of issue \(.issue)", "", (.tasks[]
    | $work[if $single then "all" else .number | tostring end] as $now
    | (if $single then $now.state == "passed" else $now.state == "joined" end) as $done
    | (if $done or $now.state == "waiting" then "" elif $now.state == "asking" then " (waiting for the user)"
       elif $now.state == "passed" then " (joining)" elif $steps[$now.step // ""] then " (\($steps[$now.step]))" else "" end) as $step
    | "- [\(if $done then "x" else " " end)] \(.number). \(.name)\($step)")' <<<"$record" | tr -d '\r')
printf '%s\n' "$text" > "$file.new"
mv -f "$file.new" "$file"
hash=$(text_hash < "$file")
[[ $hash == "$written" ]] || save_record "$1" "$(jq --arg hash "$hash" '.tasks_md_hash = $hash' <<<"$record")"
