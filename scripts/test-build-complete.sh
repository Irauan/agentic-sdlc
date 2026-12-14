#!/usr/bin/env bash
# Self-check for build/complete.sh and build/complete.jq: run with `bash scripts/test-build-complete.sh`.
# The rules are tested on complete.jq with a record and a build.md in memory; a few cases go through complete.sh in a repository.
source "$(dirname "$0")/test-build-start.sh"
format=$scripts/../docs/build.md

# Unit tests of the rules: no repository, one jq per case and the one that changes the record.
# A record of task 1 in two rounds, built from the example in docs/build.md: the first review finds a problem, its test is corrected
# with a second lock, and the next round fixes it. Task 2 has not started.
good=$(jq -Rrs '
  gsub("\r"; "") | split("```json\n")[1] | split("\n```")[0] | fromjson
  | .runs[0] as $r | .locks[0] as $l
  | def run($n; $round; $node; $result): $r + {number: $n, round: $round, node: $node, result: $result, tokens: 1000, has_lock: ($node == "test"),
      checklist: [{item: "principle-P2", result: "pass", evidence: "seen"}]};
  .issue = 7 | .branch = "feat/7-greeting"
  | .tasks = [{number: 1, name: "Print the greeting"}, {number: 2, name: "Greet by name"}]
  | .work = {"1": (.work["1"] + {state: "joined", step: "join", active: []}), "2": (.work.all + {branch: "feat/7-greeting-task-2"}), all: .work.all}
  | .runs = [run(1; 1; "test"; "done"),
      run(2; 1; "build"; "done") + {departures: [{what: "No cache.", why: "Not needed."}], missing: [{what: "The folder.", where: "README"}], extra_files: ["x.txt"]},
      run(3; 1; "run-tests"; "pass"), run(4; 1; "verify"; "pass") + {checklist: [{item: "manual-1.1", result: "pass", evidence: "seen"}]},
      run(5; 1; "review"; "fail") + {checklist: [.runs[3].checklist[1] + {item: "conventions"}]},
      run(6; 2; "test"; "done"), run(7; 2; "build"; "done"), run(8; 2; "run-tests"; "pass"), run(9; 2; "verify"; "pass"),
      run(10; 2; "review"; "pass") + {received: [1], closed: [{finding: 1, status: "fixed", evidence: "It reads well."}]}]
  | .findings[0] += {found: {task: 1, round: 1, run: 5}, status: "fixed", status_run: 10, status_evidence: "It reads well.", closings: [10]}
  | .locks = [$l + {checks: ["It is polite."]},
      $l + {checks: ["It is polite."], reason: "It expected 10.", supported_by: "requirement-1", corrections: [{what: "line 1", old: "10", new: "8"}]}]' "$format")
sections=$(jq -Rrs 'gsub("\r"; "") | split("```markdown\n# Build of issue")[1] | split("\n```")[0] | split("\n")[] | select(startswith("## "))' "$format" | tr -d '\r')
text=$(printf '%s\n' "$sections" "### Run "{1..10}": x" "### Finding 1: x")
missing() { # missing <jq change of the record> [build.md]
  jq "$1" <<<"$good" | jq -r -f "$scripts/build/complete.jq" --arg text "${2-$text}" --rawfile format "$format" | tr -d '\r'
}
passes() { local out; out=$(missing "$2" 2>&1); [[ -z $out ]] && ok "$1" || bad "$1" "$out"; }
lacks() { # lacks <name> <text> <jq change of the record> [build.md]
  local out; out=$(missing "${@:3}" 2>&1); [[ $out == *"$2"* ]] && ok "$1" || bad "$1 (expected: $2)" "$out"
}
# What the reports say and the session did not record: unrecorded in record.sh.
pending() { # pending <name> <text> <jq change of the record>
  local out; out=$(unrecorded "$(jq "$3" <<<"$good")" 2>&1); [[ $out == *"$2"* ]] && ok "$1" || bad "$1 (expected: $2)" "$out"
}

passes "a task that joined" .
passes "a task after its first round" '.runs |= .[:5] | .work["1"] += {state: "running", step: "check"} | .locks |= .[:1]
  | .findings[0] += {status: "", status_run: null, status_evidence: null, closings: []}'
lacks "a task after its tests needs its build" "Task 1 has no run of build." '.runs |= .[:1] | .work["1"] += {state: "running", step: "run-tests"}'
[[ -z $(unrecorded "$good") ]] && ok "a record with nothing unrecorded" || bad "a record with nothing unrecorded" "$(unrecorded "$good")"
pending "a test run whose lock was not recorded" "Run 1: its tests were not locked." '.locks = []'
pending "a fail without its finding" "Run 5: the fail in conventions has no finding." '.runs[4].checklist[0].finding = null'
pending "a closed finding that was not applied" "Run 10: finding 1 was not closed, and the report says that it is fixed." '.findings[0].closings = []'

while IFS= read -r section; do
  lacks "without the section ${section#\#\# }" "build.md has no section \"${section#\#\# }\"." . "${text/"$section"$'\n'/}"
done <<<"$sections"
lacks "without a run in build.md" "build.md does not have run 2." . "${text/$'### Run 2: x\n'/}"
lacks "without a finding in build.md" "build.md does not have finding 1." . "${text/'### Finding 1: x'/}"
for key in branch base locks runs findings questions; do lacks "without $key" "\"$key\"" "del(.$key)"; done
for key in task round node result commit checklist tokens; do lacks "a run without its $key" "has no \"$key\"." "del(.runs[1].$key)"; done
lacks "a run with an empty commit" 'Run 2 has no "commit".' '.runs[1].commit = null'
lacks "an item without a result" 'Run 4, item manual-1.1, has no "result".' '.runs[3].checklist[0].result = null'
lacks "an item without evidence" 'Run 4, item manual-1.1, has no "evidence".' '.runs[3].checklist[0].evidence = ""'
lacks "a departure without its reason" 'a departure, has no "why".' 'del(.runs[1].departures[0].why)'
lacks "what was missing without where it was" 'has no "where".' 'del(.runs[1].missing[0].where)'
for key in problem evidence breaks found introduced origin sent_to status; do lacks "a finding without its $key" "Finding 1 has no \"$key\"." "del(.findings[0].$key)"; done
lacks "a closed finding without evidence" 'Finding 1 has no "status_evidence".' '.findings[0].status_evidence = null'
lacks "a lock without the hash of its file" 'has no "files".' 'del(.locks[0].files)'
lacks "a second lock without its reason" 'has no "reason".' '.locks[1].reason = null'
lacks "a correction without the old expectation" 'has no "old".' 'del(.locks[1].corrections[0].old)'
lacks "a task that joined without a review" "Task 1 has no run of review." 'del(.runs[] | select(.node == "review")) | del(.findings[])'
lacks "a pass without the definition of done" "The definition of done has no evidence for item 1." '.work.all.state = "passed"'

# End to end: complete.sh reads build.md and the record of a real run, and adds what unrecorded says.
sample_repo; start_sample >/dev/null
file=.worktrees/build-7/build.md
render() { bash "$scripts/build/render.sh" 7; }
complete() { bash "$scripts/build/complete.sh" 7 2>&1; }
is_complete() { local out; out=$(complete) && [[ -z $out ]] && ok "$1" || bad "$1" "$out"; }
reports() { local out; if out=$(complete) || [[ $out != *"$2"* ]]; then bad "$1 (expected: $2)" "$out"; else ok "$1"; fi; } # reports <name> <text>

reports "no build.md" "build.md does not exist."
render; is_complete "a run that just started"
git branch feat/7-greeting; git switch -qc feat/7-greeting-task-1
commit_file test-greet.sh true $'test: greet\n\nCheck: It is polite.'
begin 1 test 1; change_record '.work["1"].step = "test"'; report 1 test '.lock = {}' >/dev/null; render
reports "a test run whose lock was not recorded, in complete.sh" "Run 1: its tests were not locked."
jq -n --arg commit "$(git rev-parse HEAD)" '{commit: $commit, command: "bash test-greet.sh", files: ["test-greet.sh"]}' > "$tmp/lock.json"
bash "$scripts/build/lock.sh" 7 1 "$tmp/lock.json"; render; is_complete "a task after its tests"

# The record of the unit tests, ended early and written by render.sh: complete.sh and render.sh agree on build.md.
save_record 7 "$(jq '.ended = {at: "2026-12-10T23:00:00Z", how: "stopped", finished: false}' <<<"$good")"; render
is_complete "a run that ended early, with task 2 not started"
for text in "Departures" "No cache. Why: Not needed." "The folder. Found in: README" "x.txt" "expected 10, now 8" "It expected 10. Supported by requirement-1" "fixed, by run 10: It reads well." \
  "Manual check: It is polite." "feat/7-greeting" "Run 10: Task 1, round 2, review" "**Tokens:** 1000" "\`principle-P2\`: pass. seen"; do
  grep -qF -- "$text" $file && ok "build.md has: $text" || bad "build.md has: $text" "$(cat $file)"
done
grep -qx "Not finished. Ended with: stopped." $file && ok "says that it did not finish" || bad "says that it did not finish" "$(head -3 $file)"
finish
