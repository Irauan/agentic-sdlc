#!/usr/bin/env bash
# Record what a node answered: report.sh <issue> <task or all> <node> <report file> [check].
# docs/build.md describes the report. Prints the number of the run, or each problem of the report and exits 1 without changing the record.
# With "check", it records nothing, and also looks at what the agent left in the worktree and at its lock. An agent checks its own
# report with it, and receive.sh does it again.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 4 || ( $# == 5 && $5 == check ) ]] || stop "Usage: report.sh <issue> <task or all> <node> <report file> [check]"
issue=$1 task=$2 node=$3
hold_record "$issue"
record=$(read_record "$issue")
head=$(task_head "$record" "$task")
items=$(bash "$here/checklist.sh" "$issue" "$task" "$node")
report=$(jq -ce 'if type == "object" then . else empty end' "$4" 2>/dev/null) || stop "- The report is not a JSON object."

# The commits that the report names and that do not exist.
unknown=$(jq -r '[.commit, (.checklist?, .failures? | arrays | .[] | .since?)] | unique[] | strings' <<<"$report" | tr -d '\r' | while read -r c; do
  [[ $c =~ ^[0-9a-f]{40}$ ]] && git cat-file -e "$c^{commit}" 2>/dev/null || echo "$c"
done | jq -Rn '[inputs | sub("\r$"; "")]')

# What the work left in the worktree, and what is wrong with the lock. A copy of verification is not looked at, since it is thrown away.
left=
checking=$([[ -z ${5:-} || $(jq -r .result <<<"$report" | tr -d '\r') == decision ]] || echo yes)
worktree=$(jq -r --arg task "$task" '.work[$task].worktree // empty' <<<"$record" | tr -d '\r')
if [[ -n $checking && $node =~ ^(test|build|review)$ && -n $worktree ]]; then
  left=$(git -C "$worktree" status --porcelain | sed 's/^/The worktree has a change that is not committed: /')
fi
if [[ -n $checking && $node == test ]]; then
  lock=$(mktemp); jq '.lock' <<<"$report" > "$lock"
  if [[ $(jq '.lock != null' <<<"$report" | tr -d '\r') == true ]]; then
    problems=$(bash "$here/lock.sh" "$issue" "$task" "$lock" check 2>&1) || left+=$'\n'$(sed 's/^/The lock: /' <<<"$problems")
  fi
  # A locked test that changed has to be in the new lock.
  changed=$(bash "$here/check-lock.sh" "$issue" "$task" 2>&1) || while IFS= read -r line; do
    [[ $line == *": the locked test "* ]] && jq -e --arg path "${line%: the locked test *}" 'type == "object" and (.files | index([$path]) != null)' "$lock" >/dev/null || left+=$'\n'"$line The lock of the report does not have it."
  done <<<"$changed"
  rm -f "$lock"
fi
left=$(jq -Rn '[inputs | sub("\r$"; "") | select(. != "")]' <<<"$left")

result=$(printf '%s\n' "$record" "$items" "$report" "$unknown" "$left" | jq -s --arg task "$task" --arg node "$node" --arg head "$head" --arg now "$(date -u +%FT%TZ)" '
  .[0] as $run | (.[1] | map(.item)) as $expected | .[2] as $report | .[3] as $unknown
  | $run.work[$task] as $work
  | ([$work.active[] | select(.node == $node)] | first) as $active
  | (if $node == "run-tests" then {received: [$run.findings[] | select(.status == "") | .number], from: $head, round: $work.round, started_at: $report.started_at}
     else {received: $active.findings, from: $active.from, round: $active.round, started_at: $active.started_at, tokens: $active.tokens} end) as $start
  | def text: type == "string" and test("[^ \t\n]");
    def needs($what; $keys): . as $o | $keys[] | select($o[.]? | text | not) | "\($what) has no \"\(.)\".";
    def list($key): $report[$key] // [] | if type == "array" then .[] else empty end;
    # A fail gets its finding from findings.sh.
    def unrecorded: if .result == "fail" or has("test") then .finding = null else . end;
    def changes: $node | IN("test", "build");
    def failure($what):
      needs($what; ["problem", "evidence", "breaks", "place", "harm"]),
      (select(has("since") | not) | "\($what) does not say since which commit, or null."),
      (select(.send_to | IN("test", "build") | not) | "\($what) is not sent to test or build."),
      (select(.known != null) | .known as $n | select($start.received | index([$n]) == null) | "\($what) names finding \($n), which the node did not receive.");
  [
    .[4][],
    (if $node != "run-tests" and $active == null then "The node \($node) of task \($task) is not running." else empty end),
    (select(($report.task | tostring) != $task or $report.node != $node or $report.round != $start.round)
      | "The report is of \($report.node) of task \($report.task), round \($report.round), not of \($node) of task \($task), round \($start.round)."),
    (select($report.commit | text | not) | "The report has no commit."),
    ($unknown[] | "The commit \(.) does not exist."),
    (select(($report.commit | text) and $unknown == [] and $report.commit != $head) | "The report is of commit \($report.commit), and the branch is at \($head)."),
    (select((changes | not) and $start.from != null and $start.from != $head) | "The branch changed while \($node) ran: it started at \($start.from) and is at \($head)."),
    (select($report.result | IN(if changes then "done", "decision" else "pass", "fail", "decision" end) | not) | "\"\($report.result)\" is not a result of \($node)."),
    (select($report.checklist | type != "array") | "The report has no checklist."),
    ($expected - [list("checklist") | .item] | .[] | select($report.result != "decision") | "The item \(.) was not answered."),
    ([list("checklist") | .item] | . - $expected | unique[] | "The item \(.) is not on the list."),
    ([list("checklist") | .item] | group_by(.)[] | select(length > 1) | "The item \(.[0]) was answered more than once."),
    (list("checklist") | "The item \(.item)" as $what
      | (select(.result | IN("pass", "fail", "not applicable") | not) | "\($what) has no result."),
        (if .result == "fail" then failure($what) else needs($what; ["evidence"]) end)),
    ([list("checklist"), (list("failures") | select(.before != true) | .result = "fail") | select(.result == "fail")] | length) as $fails
      | (select($fails > 0 and ($report.result | IN("pass", "done"))) | "The result is \($report.result), and an item failed."),
        (select($fails == 0 and $report.result == "fail") | "The result is fail, and no item failed."),
    (list("failures") | "The failure of \(.test)" as $what | needs("A failure"; ["test"]), if .before == true then needs($what; ["evidence"]) else failure($what) end),
    (list("closed") | "The closed finding \(.finding)" as $what
      | (select(changes) | "\($what) was closed by \($node), which cannot close one."),
        (.finding as $n | select(($start.received // []) | index([$n]) == null) | "\($what) was not received by the node."),
        (select(.status | IN("fixed", "withdrawn") | not) | "\($what) is neither fixed nor withdrawn."),
        needs($what; ["evidence"])),
    (select($node | IN("verify", "review")) | select($report.result != "decision")
      | (($start.received // []) - [list("closed") | .finding] - [list("checklist") | select(.result == "fail") | .known])[] | "The report does not say whether finding \(.) is still there."),
    (list("departures") | needs("A departure"; ["what", "why"])),
    (list("missing") | needs("A thing missing from the brief"; ["what", "where"])),
    (list("extra_files") | select(text | not) | "An extra file has no path."),
    (select($report.tokens | . != null and type != "number") | "The tokens are not a number."),
    (if $report.result == "decision" then ($report.question | if type == "object" then . else {} end | needs("The question"; ["reason", "evidence", "recommendation"]))
     else (select($report.question != null) | "There is a question, and the result is not decision.") end),
    (select($node == "test" and $report.result == "done" and $report.lock == null and ([$run.locks[] | select((.task | tostring) == $task)] == []))
      | "The first test of a task needs a lock."),
    (select($node != "test" and $report.lock != null) | "Only test can lock.")
  ] as $problems
  | if $problems != [] then {problems: $problems}
    else ($report.task) as $of
    | ([$run.runs[].number] | max // 0) + 1 | . as $number
    | $run
    | .runs += [{number: $number, task: $of, round: $start.round, node: $node, result: $report.result, from: $start.from, commit: $report.commit,
        started_at: $start.started_at, ended_at: $now, tokens: ($report.tokens // $start.tokens), received: $start.received,
        checklist: [list("checklist") | unrecorded], departures: [list("departures")], extra_files: [list("extra_files")], missing: [list("missing")],
        closed: [list("closed")], has_lock: ($report.lock != null), failures: [list("failures") | unrecorded]}]
    | .work[$task].active |= map(select(.node != $node))
    | .findings |= map(if (.number as $n | $start.received | index([$n])) and .sent_to == $node then .attempts += 1 else . end)
    | if $report.result == "decision" then
        .work[$task].state = "asking"
        | .questions += [{number: (([.questions[].number] | max // 0) + 1), task: $of, kind: "decision"} + ($report.question | {reason, evidence, recommendation}) + {at: $now, answer: null}]
      else . end
    | {number: $number, record: .} end')

if jq -e 'has("problems")' >/dev/null <<<"$result"; then jq -r '.problems[] | "- \(.)"' <<<"$result" | tr -d '\r' >&2; exit 1; fi
if [[ -n ${5:-} ]]; then echo "The report is complete."; exit 0; fi
save_record "$issue" "$(jq .record <<<"$result")"
jq .number <<<"$result" | tr -d '\r'
