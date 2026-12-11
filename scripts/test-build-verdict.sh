#!/usr/bin/env bash
# Self-check for build/verdict.sh: run with `bash scripts/test-build-verdict.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo; start_sample >/dev/null
verdict() { bash "$scripts/build/verdict.sh" 7 "$1"; }
passes() { local out; out=$(verdict "$2" 2>&1) && [[ $out == PASS ]] && ok "$1" || bad "$1" "$out"; }
fails_for() { # fails_for <name> <task> <reason>
  local out; if out=$(verdict "$2" 2>&1) || [[ $out != FAIL$'\n'* || $out != *"$3"* ]]; then bad "$1 (expected: $3)" "$out"; else ok "$1"; fi
}
without() { # without <name> <task> <jq change of the record> <reason>: FAIL, and PASS again once it is undone
  local good; good=$(read_record 7); change_record "$3"; fails_for "$1" "$2" "$4"; save_record 7 "$good"
}
node() { begin "$1" "$2" "${4:-1}"; report "$1" "$2" "${3:-.}" >/dev/null || bad "$1 $2"; }
tests() { change_record --arg t "$1" '.work[$t].round = 1'; report "$1" run-tests '.started_at = "2026-12-10T22:00:00Z"' >/dev/null || bad "$1 run-tests"; }
lock() { # lock <task> <test file>
  jq -n --arg commit "$(git rev-parse HEAD)" --arg file "$2" '{commit: $commit, command: "bash \($file)", files: [$file]}' > "$tmp/lock.json"
  bash "$scripts/build/lock.sh" 7 "$1" "$tmp/lock.json"
}

git branch feat/7-greeting; git switch -qc feat/7-greeting-task-1
fails_for "nothing ran" 1 "No test or manual check is locked."
commit_file test-greet.sh true "test: greet"; lock 1 test-greet.sh
node 1 test; begin 1 build 1; commit_file greet.sh "echo Hello"; report 1 build >/dev/null
tests 1
fails_for "no review yet" 1 "The node review did not run."
node 1 review
passes "a task without scenarios needs no verification" 1

git switch -q feat/7-greeting; git merge -q --no-ff -m "merge task 1" feat/7-greeting-task-1
change_record '.work["1"].state = "joined"'
git switch -qc feat/7-greeting-task-2
commit_file test-name.sh true "test: name"; lock 2 test-name.sh
node 2 test; begin 2 build 1; commit_file greet.sh 'echo "Hello $1"'; report 2 build >/dev/null
tests 2; node 2 review
fails_for "a task with a scenario needs verification" 2 "The node verify did not run."
node 2 verify
passes "a task with everything" 2

without "an open finding" 2 '.findings += [{number: 1, problem: "Wrong.", status: "", found: {task: 2}}]' "Finding 1 is open: Wrong."
without "a question without an answer" 2 '.questions += [{number: 1, task: 2, reason: "Why?", answer: null}]' "Question 1 has no answer"
without "a node still running" 2 '.work["2"].active = [{node: "review"}]' "The node review is still running."
without "a hash that changed" 2 '.locks[-1].files[0].hash = "x"' "test-name.sh: the hash in the record"
without "no tests run" 2 'del(.runs[] | select(.task == 2 and .node == "run-tests"))' "The node run-tests did not run."
without "tests that failed" 2 '(.runs[] | select(.task == 2 and .node == "run-tests")).result = "fail"' "The result of run-tests is fail."
without "a principle left out" 2 '(.runs[] | select(.task == 2 and .node == "review")).checklist |= map(select(.item != "principle-P3"))' "The item principle-P3 of review was not answered."
without "a changed file left out" 2 '(.runs[] | select(.task == 2 and .node == "review")).checklist |= map(select(.item != "file-greet.sh"))' "The item file-greet.sh of review was not answered."
without "an item that failed" 2 '(.runs[] | select(.task == 2 and .node == "verify")).checklist[0].result = "fail"' "The item scenario-2.1 of verify failed."
without "an item without a result" 2 '(.runs[] | select(.task == 2 and .node == "verify")).checklist[0].result = null' "The item scenario-2.1 of verify has no result."
without "an item without evidence" 2 '(.runs[] | select(.task == 2 and .node == "verify")).checklist[0].evidence = ""' "The item scenario-2.1 of verify has no evidence."
git commit -q --allow-empty -m "chore: one more commit"
fails_for "an approval of an older commit" 2 "The node review ran on commit"
tests 2; node 2 verify; node 2 review
passes "approved again on the new commit" 2

git switch -q feat/7-greeting; git merge -q --no-ff -m "merge task 2" feat/7-greeting-task-2
tests all; node all verify; node all review
fails_for "a task that did not join" all "Task 2 has not joined the feature branch."
change_record '.work["2"].state = "joined"'
passes "the whole issue" all
without "an item of the definition of done" all '(.runs[] | select(.task == "all" and .node == "review")).checklist |= map(select(.item != "done-8"))' "The item done-8 of review was not answered."
without "a requirement" all '(.runs[] | select(.task == "all" and .node == "verify")).checklist |= map(select(.item != "requirement-1"))' "The item requirement-1 of verify was not answered."
without "an open finding of a task" all '.findings += [{number: 1, problem: "Wrong.", status: "", found: {task: 1}}]' "Finding 1 is open"
without "no verification" all 'del(.runs[] | select(.task == "all" and .node == "verify"))' "The node verify did not run."
fails_for "a task that does not exist" 9 'The run has no task "9".'
finish
