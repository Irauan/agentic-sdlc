#!/usr/bin/env bash
# Record a problem, or close it. docs/build.md describes the finding file and the fields of a finding.
#   findings.sh add <issue> <finding file>                                      prints the number of the finding
#   findings.sh close <issue> <number> <fixed or withdrawn> <run> <evidence>
# Exits 1 and changes nothing when the record does not support it.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
usage="Usage: findings.sh add <issue> <finding file>, or findings.sh close <issue> <number> <fixed or withdrawn> <run> <evidence>"
# Runs the jq program, which gives {problem} or {record, print}, and saves the record.
apply() { # apply <issue> <json>
  if jq -e 'has("problem")' >/dev/null <<<"$2"; then stop "$(jq -r .problem <<<"$2" | tr -d '\r')"; fi
  save_record "$1" "$(jq .record <<<"$2")"
  jq -r '.print // empty' <<<"$2" | tr -d '\r'
}

case ${1:-} in
add)
  [[ $# == 3 ]] || stop "$usage"
  hold_record "$2"
  record=$(read_record "$2")
  file=$(jq -ce 'if type == "object" and (.run | type == "number") and (.item | type == "string") then . else empty end' "$3" 2>/dev/null) \
    || stop "The finding file needs the number of the run and the item."
  fail=$(printf '%s\n' "$record" "$file" | jq -sc -f "$here/findings-fail.jq")
  [[ -n $fail ]] || stop "Run $(jq .run <<<"$file" | tr -d '\r') has no fail in \"$(jq -r .item <<<"$file" | tr -d '\r')\"."

  # Which commits of the record already had the problem.
  since=$(jq -r '.since // empty' <<<"$fail" | tr -d '\r')
  having='[]'
  if [[ -n $since ]]; then
    having=$(jq -r '[.base, .runs[].from, .runs[].commit] | unique[]' <<<"$record" | tr -d '\r' | while read -r commit; do
      if git merge-base --is-ancestor "$since" "$commit" 2>/dev/null; then echo "$commit"; fi
    done | jq -Rn '[inputs | sub("\r$"; "")]')
  fi
  apply "$2" "$(printf '%s\n' "$record" "$file" "$fail" "$having" | jq -s -f "$here/findings-add.jq")" ;;
close)
  [[ $# == 6 && $3 =~ ^[0-9]+$ && $4 =~ ^(fixed|withdrawn)$ && $5 =~ ^[0-9]+$ && $6 =~ [^[:space:]] ]] || stop "$usage"
  hold_record "$2"
  apply "$2" "$(read_record "$2" | jq --argjson number "$3" --arg status "$4" --argjson by "$5" --arg evidence "$6" -f "$here/findings-close.jq")" ;;
*) stop "$usage" ;;
esac
