#!/usr/bin/env bash
# Self-check for build/verdict.sh and build/verdict.jq: run with `bash scripts/test-build-verdict.sh`.
# The rules are tested on verdict.jq with records in memory; a few cases go through verdict.sh in a repository.
source "$(dirname "$0")/test-build-start.sh"

# Unit tests of the rules: no repository, one jq per case.
head=2222222222222222222222222222222222222222 old=1111111111111111111111111111111111111111
expected='{"run-tests": ["locked-tests"], "verify": ["scenario-2.1"], "review": ["principle-P3", "file-greet.sh"]}'
# A record where task 2 and the whole issue pass, at $head.
good=$(jq -n --arg head "$head" --argjson expected "$expected" '
  def runs($t): $expected | to_entries[] | {task: $t, node: .key, result: "pass", commit: $head, checklist: [.value[] | {item: ., result: "pass", evidence: "seen"}]};
  {locks: [{task: 2}], findings: [], questions: [],
   work: {"1": {state: "joined", active: []}, "2": {state: "joined", active: []}, all: {active: []}},
   runs: [runs(2), runs("all")]}')
reasons() { # reasons <task> <jq change of the record> [jq change of the expected items] [head] [lock]
  printf '%s\n' "$(jq "$2" <<<"$good")" "$(jq "${3:-.}" <<<"$expected")" \
    | jq -rs -f "$scripts/build/verdict.jq" --arg task "$1" --arg head "${4:-$head}" --arg lock "${5:-}" | tr -d '\r'
}
passes() { local out; out=$(reasons "${@:2}" 2>&1); [[ -z $out ]] && ok "$1" || bad "$1" "$out"; }
fails_for() { # fails_for <name> <reason> <arguments of reasons>
  local out; out=$(reasons "${@:3}" 2>&1); [[ $out == *"- $2"* ]] && ok "$1" || bad "$1 (expected: $2)" "$out"
}
of2='(.runs[] | select(.task == 2 and .node == "'

passes "a task with everything" 2 .
passes "a task without scenarios needs no verification" 2 'del(.runs[] | select(.node == "verify"))' '.verify = []'
fails_for "nothing ran" "No test or manual check is locked." 2 '.locks = [] | .runs = []'
fails_for "no review yet" "The node review did not run." 2 'del(.runs[] | select(.node == "review"))'
fails_for "a task with a scenario needs verification" "The node verify did not run." 2 'del(.runs[] | select(.node == "verify"))'
fails_for "an open finding" "Finding 1 is open: Wrong." 2 '.findings += [{number: 1, problem: "Wrong.", status: "", found: {task: 2}}]'
passes "a fixed finding" 2 '.findings += [{number: 1, problem: "Wrong.", status: "fixed", found: {task: 2}}]'
passes "an open finding of another task" 2 '.findings += [{number: 1, problem: "Wrong.", status: "", found: {task: 1}}]'
fails_for "a question without an answer" "Question 1 has no answer: Why?" 2 '.questions += [{number: 1, task: 2, reason: "Why?", answer: null}]'
fails_for "a node still running" "The node review is still running." 2 '.work["2"].active = [{node: "review"}]'
fails_for "a lock that does not hold" "test-name.sh: the hash in the record" 2 . . "$head" "test-name.sh: the hash in the record differs."
fails_for "no tests run" "The node run-tests did not run." 2 'del(.runs[] | select(.node == "run-tests"))'
fails_for "tests that failed" "The result of run-tests is fail." 2 "$of2"'run-tests")).result = "fail"'
fails_for "a principle left out" "The item principle-P3 of review was not answered." 2 "$of2"'review")).checklist |= map(select(.item != "principle-P3"))'
fails_for "a changed file left out" "The item file-greet.sh of review was not answered." 2 "$of2"'review")).checklist |= map(select(.item != "file-greet.sh"))'
fails_for "an item that failed" "The item scenario-2.1 of verify failed." 2 "$of2"'verify")).checklist[0].result = "fail"'
fails_for "an item without a result" "The item scenario-2.1 of verify has no result." 2 "$of2"'verify")).checklist[0].result = null'
fails_for "an item without evidence" "The item scenario-2.1 of verify has no evidence." 2 "$of2"'verify")).checklist[0].evidence = " "'
passes "an item that does not apply" 2 "$of2"'verify")).checklist[0].result = "not applicable"'
fails_for "an approval of an older commit" "The node review ran on commit 1111111, and the branch is at 2222222." 2 "$of2"'review")).commit = "'$old'"'
passes "approved again on the new commit" 2 '.runs = [.runs[] | select(.task == 2 and .node == "review") | .commit = "'$old'"] + .runs'

ofall='(.runs[] | select(.task == "all" and .node == "'
passes "the whole issue" all .
fails_for "a task that did not join" "Task 2 has not joined the feature branch." all '.work["2"].state = "running"'
fails_for "an item of the definition of done" "The item done-8 of review was not answered." all "$ofall"'review")).checklist |= map(select(.item != "done-8"))' '.review += ["done-8"]'
fails_for "a requirement" "The item requirement-1 of verify was not answered." all . '.verify += ["requirement-1"]'
fails_for "an open finding of a task" "Finding 1 is open" all '.findings += [{number: 1, problem: "Wrong.", status: "", found: {task: 1}}]'
fails_for "no verification" "The node verify did not run." all 'del(.runs[] | select(.task == "all" and .node == "verify"))'

# End to end: verdict.sh reads the record, the checklists, and the lock of a real run.
sample_repo; start_sample >/dev/null
verdict() { bash "$scripts/build/verdict.sh" 7 "$1" 2>&1; }
git branch feat/7-greeting; git switch -qc feat/7-greeting-task-1
out=$(verdict 1); [[ $out == FAIL*"No test or manual check is locked."* ]] && ok "verdict.sh fails a task where nothing ran" || bad "verdict.sh fails a task where nothing ran" "$out"
out=$(verdict 9); [[ $out == FAIL*'The run has no task "9".'* ]] && ok "verdict.sh fails a task that does not exist" || bad "verdict.sh fails a task that does not exist" "$out"
commit_file test-greet.sh true "test: greet"
jq -n --arg commit "$(git rev-parse HEAD)" '{commit: $commit, command: "bash test-greet.sh", files: ["test-greet.sh"]}' > "$tmp/lock.json"
bash "$scripts/build/lock.sh" 7 1 "$tmp/lock.json" || bad "lock"
change_record '.work["1"].round = 1'
report 1 run-tests >/dev/null || bad "1 run-tests"
begin 1 review 1; report 1 review >/dev/null || bad "1 review"
out=$(verdict 1); [[ $out == PASS ]] && ok "verdict.sh passes a task with everything" || bad "verdict.sh passes a task with everything" "$out"
finish
