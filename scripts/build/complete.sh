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

missing=$(jq -r -f "$here/complete.jq" --rawfile text "$file" --rawfile format "$here/../../docs/build.md" <<<"$record" 2>&1 | tr -d '\r') || missing=${missing:-- The record cannot be read.}
pending=$(unrecorded "$record" | sed 's/^/- /')
[[ -z $missing$pending ]] || { printf '%s\n' "$missing" "$pending" | sed '/^$/d'; exit 1; }
