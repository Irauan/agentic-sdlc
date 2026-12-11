#!/usr/bin/env bash
# Send tasks.md and build.md to the issue, when its run ended: send.sh <issue>. Creates each document or updates the one that the
# issue has, and checks what was written. Safe to run again. Exits 1 when the record is not complete or a document is not there.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 1 ]] || stop "Usage: send.sh <issue>"
issue=$1
[[ $(read_record "$issue" | jq '.ended != null' | tr -d '\r') == true ]] || stop "The run of issue $issue did not end."
bash "$here/tasks.sh" "$issue" >&2
bash "$here/render.sh" "$issue"
missing=$(bash "$here/complete.sh" "$issue" 2>&1) || stop "The record is not complete, so it was not sent:"$'\n'"$missing"
dir=$(record_dir "$issue")
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT

list() { gh issue artifact list "$issue" --json number,name,body > "$work/documents.json" || stop "The documents of issue $issue could not be read."; }
same() { jq -e --rawfile text "$dir/$1" --arg name "$1" 'def plain: gsub("\r"; "") | sub("\n+$"; ""); [.[] | select(.name == $name)] | length == 1 and (.[0].body | plain) == ($text | plain)' "$work/documents.json" >/dev/null; }
list
for name in tasks.md build.md; do
  ! same "$name" || continue
  number=$(jq -r --arg name "$name" '[.[] | select(.name == $name) | .number] | if length > 1 then "many" else .[0] // "" end' "$work/documents.json" | tr -d '\r')
  [[ $number != many ]] || stop "Issue $issue has more than one document named $name. Ask the user which one to delete."
  if [[ -n $number ]]; then gh issue artifact edit "$issue" "$number" --body-file "$dir/$name" >/dev/null; else gh issue artifact create "$issue" --name "$name" --body-file "$dir/$name" >/dev/null; fi \
    || echo "GitHub did not confirm $name." >&2
done
list
for name in tasks.md build.md; do same "$name" || stop "The document $name on issue $issue is not the one of the run."; done
