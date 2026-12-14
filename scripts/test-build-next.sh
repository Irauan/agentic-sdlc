#!/usr/bin/env bash
# Self-check for build/next.sh, build/next.jq and build/answer.sh: run with `bash scripts/test-build-next.sh`.
# The decisions are tested on next.jq with records in memory; a run of an issue with one task goes through next.sh in a repository.
source "$(dirname "$0")/test-build-start.sh"
sample_repo
echo 'for t in test-*.sh; do [[ $t == test-all.sh ]] || bash "$t" || { echo "FAIL $t"; exit 1; }; done' > test-all.sh; git add .; git commit -qm "test: a suite"
start_sample >/dev/null

# Unit tests of the decisions: no repository, one jq per case and the one that changes the record.
head=2222222222222222222222222222222222222222 old=1111111111111111111111111111111111111111
good=$(read_record 7 | jq '.work[].worktree = "/w"')
# For the changes of the record: a run at $head, a finding of the last run, a finding fixed, a task at a step, and a round up to its tests.
defs='def ran($t; $n; $r): .runs += [{number: ((.runs | length) + 1), task: $t, node: $n, round: $r,
    result: (if $n | IN("test", "build") then "done" else "pass" end), commit: $head, received: [], checklist: [], closed: []}];
  def found($n; $to; $breaks): .runs[-1].result = "fail" | .runs[-1] as $by
    | .findings += [{number: $n, problem: "It is wrong.", place: "greet.sh:1", breaks: $breaks, sent_to: $to, status: "", found: {task: $by.task, round: $by.round, run: $by.number}}];
  def fixed($n): (.findings[] | select(.number == $n)).status = "fixed";
  def at($t; $step; $r): .work[$t] += {state: "running", step: $step, round: $r};
  def round($t; $r): ran($t; "test"; $r) | ran($t; "build"; $r) | ran($t; "run-tests"; $r);'
change() { jq --arg head "$head" --arg old "$old" "$defs $1" <<<"$good"; } # change <jq change of the record>
decide() { # decide <task> <jq change of the record> [facts, as jq arguments]: the facts not given are the ones of a run with nothing pending
  change "$2" | jq -f "$scripts/build/next.jq" "${@:3}" --arg task "$1" --arg lost "" --arg now 2026-12-10T22:00:00Z --arg head "$head" \
    --argjson tests_running false --arg pending "" --argjson verify false --argjson verdict null --argjson stopped null --arg into main | tr -d '\r'
}
gives() { # gives <name> <jq condition on the output> <arguments of decide...>
  local out; out=$(decide "${@:3}" 2>&1); jq -e "$2" >/dev/null 2>&1 <<<"$out" && ok "$1" || bad "$1 (expected: $2)" "$(jq -c '.said // .' <<<"$out" 2>/dev/null || echo "$out")"
}
says() { gives "$1" ".said | $2" "${@:3}"; } # says <name> <jq condition on the answer> <arguments of decide...>
leaves() { gives "$1" ".record | $2" "${@:3}"; } # leaves <name> <jq condition on the record that is saved> <arguments of decide...>
refuses() { # refuses <name> <text> <arguments of decide...>: stops and saves nothing
  local out; out=$(decide "${@:3}" 2>&1)
  [[ $(jq -r 'if keys == ["stop"] then .stop else empty end' <<<"$out" 2>/dev/null | tr -d '\r') == *"$2"* ]] && ok "$1" || bad "$1 (expected: $2)" "$out"
}
nodes() { echo ".do == \"start\" and [.nodes[].node] == $1 and .round == $2"; }

refuses "the whole issue before its tasks" 'have not joined the feature branch: 1, 2.' all .
refuses "a task that does not exist" 'The run has no task "9".' 9 .
refuses "a run that ended" 'The run of issue 7 ended.' all '.ended = {how: "stopped"}'
gives "asks for the worktree first" '.need == "worktree"' 1 '.work["1"].worktree = null'

# Task 1 has no scenario and no manual check, so it has no verification.
says "starts with the tests" "$(nodes '["test"]' 1)"' and .nodes[0].agent == "Issue 7, task 1, test, round 1" and .nodes[0].findings == []' 1 .
says "a second call waits" '.do == "wait"' 1 'at("1"; "test"; 1) | .work["1"].active = [{node: "test"}]'
refuses "tests that were not locked" 'its tests were not locked' 1 'at("1"; "build"; 1) | ran(1; "test"; 1)' \
  --arg pending "$(unrecorded "$(change 'ran(1; "test"; 1) | .runs[-1].has_lock = true')" 1)"
says "then the build" "$(nodes '["build"]' 1)" 1 'at("1"; "test"; 1) | ran(1; "test"; 1)'
building='at("1"; "build"; 1) | ran(1; "test"; 1) | .work["1"].active = [{node: "build", round: 1, agent: "Issue 7, task 1, build, round 1", findings: [], reason: null, lost: 0}]'
says "an agent lost once starts again" "$(nodes '["build"]' 1)"' and (.reason | test("without a report"))' 1 "$building" --arg lost build
says "and twice" "$(nodes '["build"]' 1)" 1 "$building"' | .work["1"].active[0].lost = 1' --arg lost build
says "the third time, it asks" '.do == "ask" and .question == 1 and (.reason | test("three times"))' 1 "$building"' | .work["1"].active[0].lost = 2' --arg lost build
leaves "and stops the node" '.work["1"] | .state == "asking" and .active == []' 1 "$building"' | .work["1"].active[0].lost = 2' --arg lost build
asking='at("1"; "build"; 1) | ran(1; "test"; 1) | .work["1"].state = "asking" | .questions = [{number: 1, task: 1, kind: "lost", reason: "Lost.", answer: null}]'
says "it keeps asking" '.do == "ask" and .question == 1' 1 "$asking"
says "goes on after the answer" "$(nodes '["build"]' 1)" 1 "$asking"' | .questions[0].answer = "Try again."'
built='at("1"; "build"; 1) | ran(1; "test"; 1) | ran(1; "build"; 1)'
says "then the tests" '.do == "run-tests" and .round == 1' 1 "$built"
says "waits while they run" '.do == "wait"' 1 "$built" --argjson tests_running true
failed='at("1"; "run-tests"; 1) | round(1; 1) | found(1; "build"; "locked-tests")'
says "tests that fail go back to build, with the finding" "$(nodes '["build"]' 2)"' and .nodes[0].findings == [1]' 1 "$failed"
refuses "work that fails with nothing to fix" 'Nothing is left to fix' 1 'at("1"; "run-tests"; 1) | round(1; 1) | .runs[-1].result = "fail"'
says "a task without verification has only a review" "$(nodes '["review"]' 2)" 1 "$failed"' | at("1"; "run-tests"; 2) | round(1; 2)'
decided='at("1"; "check"; 2) | round(1; 2) | ran(1; "review"; 2) | .runs[-1].result = "decision" | .work["1"].state = "asking"
  | .questions = [{number: 1, task: 1, reason: "Lost.", answer: "Try again."}, {number: 2, task: 1, kind: "decision", reason: "Which word?", answer: null}]'
says "asks what a report says that the user decides" '.do == "ask" and .question == 2 and .reason == "Which word?"' 1 "$decided"
says "and runs the same node again" "$(nodes '["review"]' 2)" 1 "$decided"' | .questions[1].answer = "Hello."'
reviewed='at("1"; "check"; 2) | round(1; 2) | ran(1; "review"; 2)'
says "passes" '.do == "passed"' 1 "$reviewed"
leaves "has the commit that passed" '.work["1"] | .state == "passed" and .step == "join" and .passed == "'"$head"'"' 1 "$reviewed"
says "a review before the last build does not count" "$(nodes '["review"]' 2)" 1 "$reviewed"' | ran(1; "build"; 2) | ran(1; "run-tests"; 2) | .work["1"].step = "run-tests"'
says "and stays so" '.do == "passed"' 1 '.work["1"].state = "passed"'
says "a conflict goes back to build" "$(nodes '["build"]' 3)"' and (.reason | test("feat/7-greeting has changes that conflict")) and .nodes[0].findings == []' 1 "$reviewed"' | .work["1"].step = "conflict"'
says "an agent that replaces a lost one is told about the conflict too" '.reason | test("conflict.*without a report")' 1 \
  'at("1"; "build"; 3) | .work["1"].active = [{node: "build", round: 3, agent: "x", findings: [], reason: "The branch has changes that conflict.", lost: 0}]' --arg lost build
says "and is reviewed again" "$(nodes '["review"]' 3)" 1 "$reviewed"' | at("1"; "run-tests"; 3) | ran(1; "build"; 3) | ran(1; "run-tests"; 3)'
says "a conflict that never ends asks" '.do == "ask" and (.reason | test("still conflicts"))' 1 'at("1"; "conflict"; 10)'
joined='.work["1"].state = "joined" | .work["2"].state = "joined"'
says "a conflict of the whole issue names the default branch" '.reason | test("The branch main has changes")' all "$joined"' | at("all"; "conflict"; 1)'

# Task 2 has a scenario. Verification and review run together, and each finds something.
checking='at("2"; "run-tests"; 1) | round(2; 1)'
says "verification and review together" "$(nodes '["verify","review"]' 1)" 2 "$checking" --argjson verify true
says "a verification that fails waits for the review" '.do == "wait"' 2 "$checking"' | ran(2; "verify"; 1) | found(2; "build"; "scenario-2.1") | .work["2"].active = [{node: "review"}]' --argjson verify true
found1='at("2"; "check"; 1) | round(2; 1) | ran(2; "verify"; 1) | found(2; "build"; "scenario-2.1") | ran(2; "review"; 1) | found(3; "build"; "conventions")'
says "a problem that only verification showed goes to test first" "$(nodes '["test"]' 2)"' and .nodes[0].findings == [2]' 2 "$found1" --argjson verify true --arg verdict FAIL
tested='| ran(2; "test"; 2) | .runs[-1].received = [2]'
says "and then both go to build" "$(nodes '["build"]' 2)"' and .nodes[0].findings == [2, 3]' 2 "$found1$tested"' | at("2"; "build"; 2)' --argjson verify true
says "each checks what it found" "$(nodes '["verify","review"]' 2)"' and [.nodes[] | .findings] == [[2], [3]]' 2 "$found1$tested"' | ran(2; "build"; 2) | ran(2; "run-tests"; 2) | at("2"; "run-tests"; 2)' --argjson verify true
found2="$found1$tested"' | ran(2; "build"; 2) | ran(2; "run-tests"; 2) | ran(2; "verify"; 2) | fixed(2) | ran(2; "review"; 2) | fixed(3) | found(4; "test"; "tests-prove") | at("2"; "check"; 2)'
says "a problem of the tests goes only to test" "$(nodes '["test"]' 3)"' and .nodes[0].findings == [4]' 2 "$found2" --argjson verify true --arg verdict FAIL
says "with nothing to build, the tests run" '.do == "run-tests" and .round == 3' 2 "$found2"' | at("2"; "build"; 3) | ran(2; "test"; 3)' --argjson verify true
says "and both check again" "$(nodes '["verify","review"]' 3)"' and [.nodes[] | .findings] == [[], [4]]' 2 "$found2"' | at("2"; "run-tests"; 3) | ran(2; "test"; 3) | ran(2; "run-tests"; 3)' --argjson verify true
says "a commit after the approval runs everything again" '.do == "run-tests" and .round == 3' 2 \
  "$found2"' | at("2"; "check"; 3) | ran(2; "test"; 3) | ran(2; "run-tests"; 3) | ran(2; "verify"; 3) | ran(2; "review"; 3) | .runs |= map(if .round == 3 then .commit = $old else . end)' --argjson verify true

# The loop stops, and the user lets it go on.
stuck='at("2"; "check"; 12) | round(2; 12) | ran(2; "verify"; 12) | ran(2; "review"; 12) | found(5; "build"; "conventions")'
reasons=$'Ten rounds ended and the work does not pass yet.\n\nOpen findings:\n- 5. It is wrong. (greet.sh:1)'
says "a loop that is not working asks" '.do == "ask" and .reason == "Ten rounds ended and the work does not pass yet."' 2 "$stuck" --argjson verify true --arg verdict FAIL --arg stopped "$reasons"
leaves "with the open findings as evidence" '.questions[-1] | .kind == "stopped" and .evidence == "Open findings:\n- 5. It is wrong. (greet.sh:1)"' 2 "$stuck" --argjson verify true --arg verdict FAIL --arg stopped "$reasons"
says "goes on, and the count starts again" "$(nodes '["build"]' 13)" 2 \
  "$stuck"' | .work["2"] += {state: "asking", counted_from: 13} | .questions = [{number: 3, task: 2, kind: "stopped", reason: "Ten rounds.", answer: "Go on."}]' --argjson verify true --arg verdict FAIL
says "task 2 passes" '.do == "passed"' 2 'at("2"; "check"; 1) | round(2; 1) | ran(2; "verify"; 1) | ran(2; "review"; 1)' --argjson verify true

# The whole issue starts with the tests.
says "the whole issue starts with the full suite" '.do == "run-tests" and .round == 1 and .task == "all"' all "$joined"
says "then is verified and reviewed" "$(nodes '["verify","review"]' 1)" all "$joined"' | at("all"; "run-tests"; 1) | ran("all"; "run-tests"; 1)' --argjson verify true
says "the whole issue passes" '.do == "passed"' all "$joined"' | at("all"; "check"; 1) | ran("all"; "run-tests"; 1) | ran("all"; "verify"; 1) | ran("all"; "review"; 1)' --argjson verify true

# An issue with one task uses only "all", and starts with its test.
single='.tasks |= .[:1] | .work = {all: .work.all}'
refuses "the number of a single task" 'uses only "all"' 1 "$single"
says "a single task starts with its test" "$(nodes '["test"]' 1)" all "$single"

# End to end: next.sh learns each fact from a real run of an issue with one task, in the worktree that it makes.
change_record '.ended = {at: "2026-12-10T23:00:00Z", how: "stopped", finished: false}'
sed '4,$d' "$sample/spec.md" > "$tmp/spec.md"
sed '/^### 2/,$d; /Part of/,/Requirement 2/d' "$sample/plan.md" > "$tmp/plan.md"
bash "$scripts/build/start.sh" 7 "$tmp/spec.md" "$tmp/plan.md" feat/7-greeting >/dev/null
folder=$(record_dir 7)
next() { bash "$scripts/build/next.sh" 7 all "$@" 2>&1; }
next_says() { # next_says <name> <jq condition on the answer> [lost <node>]
  local out; if out=$(next "${@:3}") && jq -e "$2" >/dev/null 2>&1 <<<"$out"; then ok "$1"; else bad "$1 (expected: $2)" "$out"; fi
}
lock() { # lock <command> <file>
  jq -n --arg commit "$(git rev-parse HEAD)" --arg command "$1" --arg file "$2" '{commit: $commit, command: $command, files: [$file]}' > "$tmp/lock.json"
  bash "$scripts/build/lock.sh" 7 all "$tmp/lock.json" || bad "locks $2"
}
tests() { bash "$scripts/build/run-tests.sh" 7 all; }
finds() { # finds <node> <item> <build or test>: the node fails in the item, and the finding is recorded
  report all "$1" '.result = "fail" | (.checklist[] | select(.item == "'"$2"'")) += '"$fail_item"' + {send_to: "'"$3"'", breaks: "'"$2"'", since: .commit}' >/dev/null || bad "$1 finds $2"
  jq -n --argjson run "$(read_record 7 | jq '.runs[-1].number')" --arg item "$2" '{run: $run, item: $item}' > "$tmp/finding.json"
  bash "$scripts/build/findings.sh" add 7 "$tmp/finding.json" >/dev/null
}

# Each next.sh call costs seconds, so the nodes between the calls start as next.sh would start them, with begin.
next_says "starts with the tests, in a new worktree" "$(nodes '["test"]' 1)"
grep -q '1. Print the greeting (testing)' "$folder/tasks.md" && ok "updates tasks.md" || bad "updates tasks.md" "$(cat "$folder/tasks.md")"
[[ -s $folder/build.md ]] && ok "updates build.md" || bad "updates build.md"
cd "$folder/feature" || exit 1
commit_file test-greet.sh '[[ $(bash greet.sh) == Hello ]]' "test: greet"; report all test '.lock = {}' >/dev/null
echo $$ > "$folder/tests-all.pid"
next_says "waits while the tests run" '.do == "wait"'
out=$(tests 2>&1) && bad "does not run them twice" || { [[ $out == *"already running"* ]] && ok "does not run them twice" || bad "does not run them twice" "$out"; }
echo 999999 > "$folder/tests-all.pid"
out=$(next) && bad "refuses tests that were not locked, after a test run that was killed" "$out" \
  || { [[ $out == *"its tests were not locked"* ]] && ok "refuses tests that were not locked, after a test run that was killed" || bad "refuses tests that were not locked, after a test run that was killed" "$out"; }
lock "bash test-greet.sh" test-greet.sh
begin all build 1; commit_file greet.sh "echo Hello"; report all build >/dev/null
tests >/dev/null || bad "the tests pass"
begin all verify 1; finds verify requirement-1 build
begin all review 1; report all review >/dev/null
change_record '.questions += [{number: 1, task: "all", kind: "decision", reason: "Which word?", evidence: "x", recommendation: "Hello", at: "2026-12-10T22:00:00Z", answer: null}]'
check "records the answer" bash "$scripts/build/answer.sh" 7 1 "Hello."
bash "$scripts/build/answer.sh" 7 1 "Again." 2>/dev/null && bad "a question answered twice" || ok "a question answered twice"
next_says "a problem that only verification showed goes to test first" "$(nodes '["test"]' 2)"' and .nodes[0].findings == [1] and (.nodes[0].prompt | test("all-2-test.md"))'
grep -q "Answer: Hello." "$folder/nodes/all-2-test.md" && ok "the agent receives the answer" || bad "the agent receives the answer"

# A stopped loop counts its rounds again from the answer.
change_record '.questions += [{number: 2, task: "all", kind: "stopped", reason: "Ten rounds.", answer: null}] | .work.all.round = 12'
bash "$scripts/build/answer.sh" 7 2 "Go on."
check "counts from the new round" record_has '.work.all.counted_from == 13 and .questions[-1].answer == "Go on."'

change_record '.work.all.state = "running"'
bash "$scripts/build/end.sh" 7 "pull request" https://x/1 2>/dev/null && bad "no pull request without the PASS" || ok "no pull request without the PASS"
check "ends the run" bash "$scripts/build/end.sh" 7 stopped
check "which did not finish" record_has '.ended | .how == "stopped" and .finished == false'
out=$(next) && bad "refuses a run that ended" "$out" || { [[ $out == *"The run of issue 7 ended."* ]] && ok "refuses a run that ended" || bad "refuses a run that ended" "$out"; }
bash "$scripts/build/end.sh" 7 stopped 2>/dev/null && bad "ends only once" || ok "ends only once"
change_record '.ended = null | .work.all.state = "passed"'
check "ends with the pull request" bash "$scripts/build/end.sh" 7 "pull request" https://x/1
check "which finished" record_has '.ended.finished == true and .pull_request == "https://x/1"'
finish
