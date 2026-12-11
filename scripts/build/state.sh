#!/usr/bin/env bash
# Set the labels of the issue to what the record says: state.sh <issue>. docs/labels.md describes them.
# It uses GitHub only when the labels have to change. Exits 1 when GitHub refuses, and the next call tries again.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/record.sh"
[[ $# == 1 ]] || stop "Usage: state.sh <issue>"
record=$(read_record "$1")
file=$(record_dir "$1")/state.txt
labels=$(jq -r '
  .work.all as $all
  | if .ended.how == "returned" then "lane:backlog,\(.ended.to)"
    elif $all.state == "passed" then "lane:build,build:reviewed"
    # Work that the whole issue sent back is being built again.
    elif (.tasks | length) > 1 and all(.work | to_entries[] | select(.key != "all"); .value.state == "joined") and ($all.step | IN("test", "build", "conflict") | not)
      then "lane:build,build:implemented"
    else "lane:build" end' <<<"$record" | tr -d '\r')
[[ ! -f $file || $(cat "$file") != "$labels" ]] || exit 0
now=$(gh issue view "$1" --json labels --jq '.labels[].name | select(test("^(lane|backlog|build):"))' 2>/dev/null | tr -d '\r') || stop "The labels of issue $1 could not be read, so they were not changed."
changes=()
for label in ${labels//,/ }; do grep -qxF "$label" <<<"$now" || changes+=(--add-label "$label"); done
for label in $now; do [[ ,$labels, == *",$label,"* ]] || changes+=(--remove-label "$label"); done
[[ ${#changes[@]} == 0 ]] || gh issue edit "$1" "${changes[@]}" >/dev/null 2>&1 || stop "The labels of issue $1 could not be set to $labels."
echo "$labels" > "$file"
