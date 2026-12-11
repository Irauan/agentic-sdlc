#!/usr/bin/env bash
# Notice a loop that no longer improves: stop.sh <issue> <task or all>. Call it when every node of the round has ended.
# Exits 0 when the loop can go on. Otherwise prints the conditions that it reached and the open findings, and exits 1.
# Only the rounds from counted_from on count, which moves when the user lets a stopped loop go on.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/record.sh"
[[ $# == 2 ]] || stop "Usage: stop.sh <issue> <task or all>"
record=$(read_record "$1")
jq -e --arg task "$2" '.work | has($task)' >/dev/null <<<"$record" || stop "The run has no task \"$2\"."
reasons=$(jq -r --arg task "$2" '
  .work[$task] as $work
  | [.runs[] | select((.task | tostring) == $task)] as $runs
  | [.findings[] | select((.found.task | tostring) == $task)] as $findings
  | $work.counted_from as $first | $work.round as $round
  | [$findings[] | select(.status == "")] as $open
  | def checks: .node | IN("run-tests", "verify", "review");
    # How many findings were open when a round ended.
    def open_after($r): ([$runs[] | select(.round <= $r) | .number] | max // 0) as $end
      | [$findings[] | select(([.found.run, .again[] | select(. <= $end)] | max // 0) > ([.closings[] | select(. <= $end)] | max // 0))] | length;
    # The last three rounds, when at least three count.
    def three_in_a_row(test): $round - 2 >= $first and all(range($round - 2; $round + 1); test);
  if $open == [] then empty else
    [
      (select(three_in_a_row(. as $r | any($findings[]; .found.round == $r and .origin == "fix")))
        | "Fixes introduced new problems in three rounds in a row."),
      ($open[] | .number as $number | .found.run as $by
        | [$runs[] | select(.round >= $first and (checks | not) and any(.received[]; . == $number))] as $received
        | (.sent_to as $to | [$received[] | select(.node == $to) | .number]) as $attempts
        # It is still there only when the node that finds it looked again after the last attempt.
        | ([$runs[] | select(.number == $by) | .node] | first) as $node
        | select(($attempts | length) >= 2 and any($runs[]; .node == $node and .number > $attempts[-1]))
        | "Finding \($number) is still there after \($attempts | length) attempts to fix it."),
      (select($round - 3 >= $first and three_in_a_row(open_after(.) >= open_after(. - 1)))
        | "The number of open findings did not shrink for three rounds in a row."),
      (select($round - $first + 1 >= 10) | "Ten rounds ended and the work does not pass yet.")
    ] | if . == [] then empty else .[], "", "Open findings:", ($open[] | "- \(.number). \(.problem) (\(.place))") end
  end' <<<"$record" | tr -d '\r')
[[ -z $reasons ]] || { echo "$reasons"; exit 1; }
