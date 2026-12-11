#!/usr/bin/env bash
# Self-check for build/next.sh and build/answer.sh: run with `bash scripts/test-build-next.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo
echo 'for t in test-*.sh; do [[ $t == test-all.sh ]] || bash "$t" || { echo "FAIL $t"; exit 1; }; done' > test-all.sh; git add .; git commit -qm "test: a suite"
start_sample >/dev/null
# The tests of this file work in the main checkout instead of in worktrees.
change_record --arg here "$PWD" '.work[].worktree = $here'
folder=.worktrees/build-7
next() { bash "$scripts/build/next.sh" 7 "$@" 2>&1; }
says() { # says <name> <jq condition on the answer> <arguments of next.sh...>
  local out; if out=$(next "${@:3}") && jq -e "$2" >/dev/null 2>&1 <<<"$out"; then ok "$1"; else bad "$1 (expected: $2)" "$out"; fi
}
refuses() { # refuses <name> <text> <arguments of next.sh...>
  local before out; before=$(read_record 7)
  if out=$(next "${@:3}") || [[ $out != *"$2"* || $(read_record 7) != "$before" ]]; then bad "$1 (expected: $2)" "$out"; else ok "$1"; fi
}
nodes() { echo ".do == \"start\" and [.nodes[].node] == $1 and .round == $2"; }
lock() { # lock <task> <command> <file> [jq change]
  jq -n --arg commit "$(git rev-parse HEAD)" --arg command "$2" --arg file "$3" '{commit: $commit, command: $command, files: [$file]} | '"${4:-.}" > "$tmp/lock.json"
  bash "$scripts/build/lock.sh" 7 "$1" "$tmp/lock.json" || bad "locks $3"
}
again='. + {reason: "It proves a finding.", supported_by: "requirement-2"}'
tests() { bash "$scripts/build/run-tests.sh" 7 "$1"; }
finds() { # finds <task> <node> <item> <build or test>: the node fails in the item, and the finding is recorded
  report "$1" "$2" '.result = "fail" | (.checklist[] | select(.item == "'"$3"'")) += '"$fail_item"' + {send_to: "'"$4"'", breaks: "'"$3"'", since: .commit}' >/dev/null || bad "$2 finds $3"
  jq -n --argjson run "$(read_record 7 | jq '.runs[-1].number')" --arg item "$3" '{run: $run, item: $item}' > "$tmp/finding.json"
  bash "$scripts/build/findings.sh" add 7 "$tmp/finding.json" >/dev/null
}
closes() { # closes <task> <node>: the node passes, and what it received is fixed
  local run number; run=$(report "$1" "$2") || bad "$2 passes" "$run"
  for number in $(read_record 7 | jq '.runs[-1].closed[].finding' | tr -d '\r'); do bash "$scripts/build/findings.sh" close 7 "$number" fixed "$run" "gone"; done
}

refuses "the whole issue before its tasks" 'have not joined the feature branch: 1, 2.' all
refuses "a task that does not exist" 'The run has no task "9".' 9
git branch feat/7-greeting; git switch -qc feat/7-greeting-task-1

# Task 1 has no scenario and no manual check, so it has no verification.
says "starts with the tests" "$(nodes '["test"]' 1)"' and .nodes[0].agent == "Issue 7, task 1, test, round 1" and .nodes[0].findings == []' 1
says "a second call waits" '.do == "wait"' 1
grep -q '1. Print the greeting (testing)' $folder/tasks.md && ok "updates tasks.md" || bad "updates tasks.md" "$(cat $folder/tasks.md)"
[[ -s $folder/build.md ]] && ok "updates build.md" || bad "updates build.md"
commit_file test-greet.sh '[[ $(bash greet.sh) == Hello ]]' "test: greet"; report 1 test '.lock = {}' >/dev/null
refuses "tests that were not locked" 'its tests were not locked' 1
lock 1 "bash test-greet.sh" test-greet.sh
says "then the build" "$(nodes '["build"]' 1)" 1
says "an agent lost once starts again" "$(nodes '["build"]' 1)"' and (.reason | test("without a report"))' 1 lost build
says "and twice" "$(nodes '["build"]' 1)" 1 lost build
says "the third time, it asks" '.do == "ask" and .question == 1 and (.reason | test("three times"))' 1 lost build
says "it keeps asking" '.do == "ask" and .question == 1' 1
bash "$scripts/build/answer.sh" 7 1 "Try again." || bad "records the answer"
says "goes on after the answer, which the agent receives" "$(nodes '["build"]' 1)"' and (.nodes[0].prompt | test("1-1-build.md"))' 1
commit_file greet.sh "echo Hi"; report 1 build >/dev/null
says "then the tests" '.do == "run-tests" and .round == 1' 1
echo $$ > $folder/tests-1.pid
says "waits while they run" '.do == "wait"' 1
out=$(tests 1 2>&1) && bad "does not run them twice" || { [[ $out == *"already running"* ]] && ok "does not run them twice" || bad "does not run them twice" "$out"; }
echo 999999 > $folder/tests-1.pid
says "and runs them again after a run that was killed" '.do == "run-tests"' 1
tests 1 >/dev/null
says "tests that fail go back to build, with the finding" "$(nodes '["build"]' 2)"' and .nodes[0].findings == [1]' 1
commit_file greet.sh "echo Hello"; report 1 build >/dev/null; next 1 >/dev/null; tests 1
says "a task without verification has only a review" "$(nodes '["review"]' 2)" 1
report 1 review '.result = "decision" | .checklist = [] | .question = {reason: "Which word?", evidence: "x", recommendation: "Hello"}' >/dev/null
says "asks what a report says that the user decides" '.do == "ask" and .question == 2 and .reason == "Which word?"' 1
bash "$scripts/build/answer.sh" 7 2 "Hello."
says "and runs the same node again" "$(nodes '["review"]' 2)"' and .nodes[0].node == "review"' 1
closes 1 review
says "passes" '.do == "passed"' 1
says "and stays so" '.do == "passed"' 1
check "has the commit that passed" record_has '.work["1"] | .state == "passed" and .step == "join" and .passed == "'"$(git rev-parse HEAD)"'"'
change_record '.work["1"] += {state: "running", step: "conflict"}'
says "a conflict goes back to build" "$(nodes '["build"]' 3)"' and (.reason | test("conflict")) and .nodes[0].findings == []' 1
says "an agent that replaces a lost one is told about the conflict too" '.reason | test("conflict.*without a report")' 1 lost build
git commit -q --allow-empty -m "chore: solve the conflict"; report 1 build >/dev/null; next 1 >/dev/null; tests 1
says "and is reviewed again" "$(nodes '["review"]' 3)" 1
closes 1 review; next 1 >/dev/null
good=$(read_record 7); change_record '.work["1"] += {state: "running", step: "conflict", round: 10}'
says "a conflict that never ends asks" '.do == "ask" and (.reason | test("still conflicts"))' 1
save_record 7 "$good"
git switch -q feat/7-greeting; git merge -q --no-ff -m "merge task 1" feat/7-greeting-task-1
change_record '.work["1"].state = "joined"'

# Task 2 has a scenario. Verification and review run together, and each finds something.
git switch -qc feat/7-greeting-task-2
next 2 >/dev/null; commit_file test-name.sh '[[ $(bash greet.sh Ana) == "Hello Ana" ]]' "test: name"; report 2 test '.lock = {}' >/dev/null; lock 2 "bash test-name.sh" test-name.sh
next 2 >/dev/null; commit_file greet.sh '[[ -n $1 ]] && echo "Hello $1" || echo Hello'; report 2 build >/dev/null; next 2 >/dev/null; tests 2
says "verification and review together" "$(nodes '["verify","review"]' 1)" 2
finds 2 verify scenario-2.1 build
says "a verification that fails waits for the review" '.do == "wait"' 2
finds 2 review conventions build
says "a problem that only verification showed goes to test first" "$(nodes '["test"]' 2)"' and [.nodes[0].findings[]] == [2]' 2
commit_file test-empty.sh true "test: empty name"; report 2 test '.lock = {}' >/dev/null; lock 2 "bash test-name.sh && bash test-empty.sh" test-empty.sh "$again"
says "and then both go to build" "$(nodes '["build"]' 2)"' and [.nodes[0].findings[]] == [2, 3]' 2
commit_file greet.sh 'echo "Hello${1:+ $1}"'; report 2 build >/dev/null; next 2 >/dev/null; tests 2
says "each checks what it found" "$(nodes '["verify","review"]' 2)"' and [.nodes[] | [.findings[]]] == [[2], [3]]' 2
closes 2 verify; finds 2 review tests-prove test
change_record '.findings |= map(if .number == 3 then .status = "fixed" | .status_run = .found.run | .status_evidence = "gone" else . end) | .runs[-1].closed = []'
says "a problem of the tests goes only to test" "$(nodes '["test"]' 3)"' and [.nodes[0].findings[]] == [4]' 2
commit_file test-empty.sh "true again" "test: prove it"; report 2 test '.lock = {}' >/dev/null; lock 2 "bash test-name.sh && bash test-empty.sh" test-empty.sh "$again"
says "with nothing to build, the tests run" '.do == "run-tests" and .round == 3' 2
tests 2
says "and both check again" "$(nodes '["verify","review"]' 3)" 2
closes 2 verify; closes 2 review
git commit -q --allow-empty -m "chore: late"
says "a commit after the approval runs everything again" '.do == "run-tests" and .round == 3' 2
tests 2; next 2 >/dev/null; closes 2 verify; finds 2 review conventions build

# The loop stops, and the user lets it go on.
change_record '.work["2"].round = 12 | .runs |= map(if .task == 2 and .round == 3 then .round = 12 else . end) | .findings[-1].found.round = 12'
says "a loop that is not working asks" '.do == "ask" and (.reason | test("Ten rounds"))' 2
check "with the open findings as evidence" record_has '.questions[-1] | .kind == "stopped" and (.evidence | test("5. It is wrong."))'
bash "$scripts/build/answer.sh" 7 3 "Go on."
says "goes on, and the count starts again" "$(nodes '["build"]' 13)" 2
check "counts from the new round" record_has '.work["2"].counted_from == 13'
bash "$scripts/build/answer.sh" 7 3 "Again." 2>/dev/null && bad "a question answered twice" || ok "a question answered twice"
commit_file greet.sh 'echo "Hello${1:+ $1}" # right'; report 2 build >/dev/null; next 2 >/dev/null; tests 2; next 2 >/dev/null; closes 2 verify; closes 2 review
says "task 2 passes" '.do == "passed"' 2

# The whole issue starts with the tests.
git switch -q feat/7-greeting; git merge -q --no-ff -m "merge task 2" feat/7-greeting-task-2
change_record '.work["2"].state = "joined"'
says "the whole issue starts with the full suite" '.do == "run-tests" and .round == 1 and .task == "all"' all
tests all; says "then is verified and reviewed" "$(nodes '["verify","review"]' 1)" all
closes all verify; closes all review
says "the whole issue passes" '.do == "passed"' all
check "the record is complete" bash "$scripts/build/complete.sh" 7

# An issue with one task uses only "all", and starts with its test.
change_record '.tasks |= .[:1] | .work = {all: (.work.all + {state: "waiting", step: null, round: 0, passed: null})} | .runs = [] | .findings = [] | .locks = [] | .questions = []'
refuses "the number of a single task" 'uses only "all"' 1
says "a single task starts with its test" "$(nodes '["test"]' 1)" all
bash "$scripts/build/end.sh" 7 "pull request" https://x/1 2>/dev/null && bad "no pull request without the PASS" || ok "no pull request without the PASS"
check "ends the run" bash "$scripts/build/end.sh" 7 stopped
check "which did not finish" record_has '.ended | .how == "stopped" and .finished == false'
refuses "a run that ended" 'The run of issue 7 ended.' all
bash "$scripts/build/end.sh" 7 stopped 2>/dev/null && bad "ends only once" || ok "ends only once"
change_record '.ended = null | .work.all.state = "passed"'
check "ends with the pull request" bash "$scripts/build/end.sh" 7 "pull request" https://x/1
check "which finished" record_has '.ended.finished == true and .pull_request == "https://x/1"'
finish
