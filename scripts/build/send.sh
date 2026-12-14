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
differ() { jq -nr -f "$here/send.jq" --rawfile tasks "$dir/tasks.md" --rawfile build "$dir/build.md" "$work/documents.json" | tr -d '\r'; }
list
while IFS=$'\t' read -r -u 3 name number; do
  [[ $number != many ]] || stop "Issue $issue has more than one document named $name. Ask the user which one to delete."
  if [[ -n $number ]]; then gh issue artifact edit "$issue" "$number" --body-file "$dir/$name" >/dev/null; else gh issue artifact create "$issue" --name "$name" --body-file "$dir/$name" >/dev/null; fi \
    || echo "GitHub did not confirm $name." >&2
done 3< <(differ)
list
name=$(differ) || stop "The documents on issue $issue could not be compared with the ones of the run."
name=${name%%$'\t'*}
[[ -z $name ]] || stop "The document $name on issue $issue is not the one of the run."
