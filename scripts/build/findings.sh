#!/usr/bin/env bash
# Record a problem, or close it. docs/build.md describes the finding file and the fields of a finding.
#   findings.sh add <issue> <finding file>                                      prints the number of the finding
#   findings.sh close <issue> <number> <fixed or withdrawn> <run> <evidence>
# Exits 1 and changes nothing when the record does not support it.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/record.sh"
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
  fail=$(printf '%s\n' "$record" "$file" | jq -sc '.[1] as $file | .[0].runs[] | select(.number == $file.run)
    | [(.checklist[] | select(.result == "fail" and .item == $file.item)), (.failures | to_entries[] | select("failure-\(.key + 1)" == $file.item) | .value)] | first // empty')
  [[ -n $fail ]] || stop "Run $(jq .run <<<"$file" | tr -d '\r') has no fail in \"$(jq -r .item <<<"$file" | tr -d '\r')\"."

  # Which commits of the record already had the problem.
  since=$(jq -r '.since // empty' <<<"$fail" | tr -d '\r')
  having='[]'
  if [[ -n $since ]]; then
    having=$(jq -r '[.base, .runs[].from, .runs[].commit] | unique[]' <<<"$record" | tr -d '\r' | while read -r commit; do
      if git merge-base --is-ancestor "$since" "$commit" 2>/dev/null; then echo "$commit"; fi
    done | jq -Rn '[inputs | sub("\r$"; "")]')
  fi
  apply "$2" "$(printf '%s\n' "$record" "$file" "$fail" "$having" | jq -s '
    .[0] as $run | .[1] as $file | .[2] as $fail | .[3] as $having
    | def has_it: . as $commit | $having | index([$commit]) != null;
    ($run.runs[] | select(.number == $file.run)) as $found
    | ($file.number // $fail.known) as $known
    | def link($number): (.runs[] | select(.number == $file.run)) |= (
        (.checklist[] | select(.result == "fail" and .item == $file.item) | .finding) = $number
        | .failures |= (to_entries | map(if "failure-\(.key + 1)" == $file.item then .value.finding = $number else . end | .value)));
    if $fail.finding != null then {problem: "This fail is already finding \($fail.finding)."}
    elif $fail.before == true then {problem: "This test already failed before the story, so it is not a finding."}
    elif $known != null then
      if any($run.findings[]; .number == $known) | not then {problem: "There is no finding \($known)."}
      else {print: $known, record: ($run | link($known)
        | (.findings[] | select(.number == $known)) |= (
            .sent_to = $fail.send_to
            | if .status != "" then .again += [$file.run] | .status = "" | .status_run = null | .status_evidence = null else . end))} end
    else
      (([$run.findings[].number] | max // 0) + 1) as $number
      | (if $fail.since == null then "unknown"
         elif $run.base | has_it then "before"
         else [$run.runs[] | select((.commit | has_it) and (.from | has_it | not))] | sort_by(.number) | first // "unknown" end) as $by
      | (if $by == "unknown" then "unknown"
         elif $by != "before" and $by.received != [] then "fix"
         elif any($run.runs[]; .number < $found.number and .node == $found.node and (.commit | has_it)
           and (.task == $found.task or $found.task == "all" or ($by != "before" and .task == $by.task))) then "missed"
         else "new" end) as $origin
      | {print: $number, record: ($run | link($number) | .findings += [{number: $number} + ($fail | {problem, evidence, breaks, place, harm})
        + {found: {task: $found.task, round: $found.round, run: $found.number}, since: $fail.since,
           introduced: (if $by | type == "object" then {task: $by.task, round: $by.round, run: $by.number} else $by end),
           origin: $origin, sent_to: $fail.send_to, attempts: 0, again: [], closings: [], status: "", status_run: null, status_evidence: null}])}
    end')" ;;
close)
  [[ $# == 6 && $3 =~ ^[0-9]+$ && $4 =~ ^(fixed|withdrawn)$ && $5 =~ ^[0-9]+$ && $6 =~ [^[:space:]] ]] || stop "$usage"
  hold_record "$2"
  apply "$2" "$(read_record "$2" | jq --argjson number "$3" --arg status "$4" --argjson by "$5" --arg evidence "$6" '
    ([.findings[] | select(.number == $number)] | first) as $finding
    | ([.runs[] | select(.number == $by)] | first) as $run
    | if $finding == null then {problem: "There is no finding \($number)."}
      elif $run == null then {problem: "There is no run \($by)."}
      elif $finding.status != "" then {problem: "Finding \($number) is already \($finding.status)."}
      elif $run.node | IN("test", "build") then {problem: "Run \($by) is of \($run.node), which cannot close a finding."}
      elif $status == "withdrawn" and $run.node == "run-tests" then {problem: "Only a verification or a review can withdraw a finding."}
      elif $by <= ([$finding.found.run, $finding.again[]] | max) or any($run.checklist[], $run.failures[]; .finding == $number)
        then {problem: "Run \($by) found the problem or is older, so it cannot close finding \($number)."}
      else {record: ((.findings[] | select(.number == $number)) |= (.status = $status | .status_run = $by | .status_evidence = $evidence | .closings += [$by]))} end')" ;;
*) stop "$usage" ;;
esac
