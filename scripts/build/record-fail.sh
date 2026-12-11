#!/usr/bin/env bash
# Record a fail of a report as a finding: record-fail.sh <issue> <run> <item> <number of the finding that it is, or new>.
# The other fails of that run that say the same problem, or break the same thing, in the same place are recorded with it.
# Prints the number of the finding.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 4 && $2 =~ ^[0-9]+$ && $4 =~ ^([0-9]+|new)$ ]] || stop "Usage: record-fail.sh <issue> <run> <item> <number or new>"
issue=$1 run=$2 item=$3 number=$4
items=$(read_record "$issue" | jq -r --argjson run "$run" --arg item "$item" "$same_fails"' .runs[] | select(.number == $run) | same_fails($item)[].item' | tr -d '\r')
[[ -n $items ]] || stop "Run $run has no fail in \"$item\" that is not recorded."
file=$(mktemp); trap 'rm -f "$file"' EXIT
[[ $number != new ]] || number=null
while IFS= read -r item; do
  jq -n --argjson run "$run" --arg item "$item" --argjson number "$number" '{run: $run, item: $item, number: $number}' > "$file"
  number=$(bash "$here/findings.sh" add "$issue" "$file")
done <<<"$items"
echo "$number"
