#!/usr/bin/env bash
# Self-check for build/run-tests.sh: run with `bash scripts/test-build-run-tests.sh`.
# The rules are tested on failed-tests.sh and the jq files of run-tests.sh with inputs in memory; a few cases run run-tests.sh in a repository.
source "$(dirname "$0")/test-build-start.sh"
equals() { [[ $2 == "$3" ]] && ok "$1" || bad "$1" "expected: $3"$'\n'"got: $2"; } # equals <name> <actual> <expected>

# What a failed command names: one process per case, no repository.
names() { equals "$1" "$(printf '%s\n' "$2" | bash "$scripts/build/failed-tests.sh" "bash test.sh" | tr -d '\r')" "$3"; } # names <name> <output> <failures>
names "TAP, without the number of the test" $'ok 1 - adds\nnot ok 2 - greets\n1..2\n# fail 1' "not ok - greets"
names "jest, without the time and the summary" $'PASS src/a.test.js\n  ✕ adds numbers (5 ms)\n  ✓ subtracts (1 ms)\nTests:       1 failed, 1 passed, 2 total' "✕ adds numbers"
names "pytest, without the summary" $'FAILED tests/test_a.py::test_one - assert 1 == 2\n==== 1 failed, 3 passed in 0.12s ====' "FAILED tests/test_a.py::test_one - assert 1 == 2"
names "a time at the end, in any form" $'FAIL test-old.sh (0.123 s)\nFAIL test-new.sh [12ms]\n2 failed' $'FAIL test-old.sh\nFAIL test-new.sh'
names "colors, carriage returns, and a test named twice" $'\e[31mFAIL\e[0m src/a.test.js\r\n\e[31mFAIL\e[0m src/a.test.js\r' "FAIL src/a.test.js"
names "go" $'--- FAIL: TestGreet (0.00s)\nFAIL\texample.com/greet\t0.002s' $'--- FAIL: TestGreet\nFAIL\texample.com/greet'
names "a command that fails without naming a test is one failure" $'Unfailed is not a word\nfailures: 2\nFailed: 3' "bash test.sh"

# Which commands run.
commands() { jq -r --arg task "$1" -f "$scripts/build/commands.jq" <<<"$2" | tr -d '\r'; } # commands <task> <record>
locks='"locks": [{"task": 1, "command": "bash a.sh"}, {"task": 2, "command": "bash b.sh"}, {"task": 1, "command": "bash a.sh && bash c.sh"}]'
equals "only the task's tests run" "$(commands 1 "{$locks, \"commands\": {\"tests\": \"bash all.sh\"}}")" "bash a.sh && bash c.sh"
equals "the suite and the architecture tests" "$(commands all "{$locks, \"commands\": {\"tests\": \"bash all.sh\", \"architecture\": \"bash layers.sh\"}}")" $'bash all.sh\nbash layers.sh'
equals "without a suite, the locked tests run" "$(commands all "{$locks, \"commands\": {\"tests\": null, \"architecture\": null}}")" $'bash a.sh && bash c.sh\nbash b.sh'
equals "an empty suite is no suite" "$(commands all "{$locks, \"commands\": {\"tests\": \"\"}}")" $'bash a.sh && bash c.sh\nbash b.sh'

# The failures of a command.
failures() { # failures <task> <failed> <before> [since] [failures so far]
  jq -c --arg task "$1" --arg failed "$2" --arg before "$3" --argjson since "${4:-\"abc\"}" --arg saved evidence/out.txt -f "$scripts/build/failures.jq" <<<"${5:-[]}"
}
f=$(failures 1 $'not ok - greets\r\n' "")
equals "a failure of a task's locked tests" "$f" '[{"test":"not ok - greets","problem":"A test fails: not ok - greets","evidence":"The output is in evidence/out.txt.","breaks":"locked-tests","place":"not ok - greets","harm":"What this test proves does not work.","since":"abc","send_to":"build","known":null,"before":false}]'
equals "a new failure next to the old one" "$(failures all $'FAIL test-new.sh\nFAIL test-old.sh' $'FAIL test-old.sh\n' null "$f" | jq -c 'map([.test, .breaks, .before, .since])')" \
  '[["not ok - greets","locked-tests",false,"abc"],["FAIL test-new.sh","done-4",false,null],["FAIL test-old.sh","done-4",true,null]]'

# The report.
report_of() { # report_of <task> <failures> <ran> <architecture> <checklist items>
  jq -c --arg task "$1" --argjson failures "$2" --argjson ran "$3" --argjson architecture "$4" --arg head 2222222222222222222222222222222222222222 \
    --arg started 2026-12-10T22:00:00Z --argjson round 1 -f "$scripts/build/run-tests.jq" <<<"$5"
}
r=$(report_of 1 "[$(jq -c '.[0]' <<<"$f")]" '"`bash test-greet.sh`"' true '[{"item": "locked-tests"}]')
equals "a new failure fails the item" "$(jq -c '[.task, .result, .checklist[0].result, .checklist[0].place, (.checklist[0] | has("test") or has("before"))]' <<<"$r")" '[1,"fail","fail","not ok - greets",false]'
r=$(report_of all '[]' '"`bash test-all.sh`"' false '[{"item": "done-4"}, {"item": "done-5"}]')
equals "passes on a clean copy" "$(jq -c '[.task, .result, .checklist[1].evidence]' <<<"$r")" '["all","pass","`bash test-all.sh` passed on a clean copy of 2222222."]'
equals "says that the architecture was not checked" "$(jq -r '.checklist[0].evidence' <<<"$r")" "\`bash test-all.sh\` passed on a clean copy of 2222222. The architecture was not checked, since the repository has no architecture tests."
equals "says nothing of the architecture when it has tests" "$(report_of all '[]' '"`bash test-all.sh`"' true '[{"item": "done-4"}]' | jq -r '.checklist[0].evidence')" "\`bash test-all.sh\` passed on a clean copy of 2222222."
equals "nothing to run" "$(report_of 1 '[]' '""' true '[{"item": "locked-tests"}]' | jq -c '[.result, .checklist[0].result]')" '["pass","not applicable"]'

# Its own findings, against its last run.
own() { jq -c --arg task "$1" -f "$scripts/build/own-findings.jq" <<<"$2"; } # own <task> <record>
runs='"runs": [{"number": 1, "node": "build"}, {"number": 2, "node": "run-tests"}, {"number": 3, "node": "run-tests", "failures": [{"test": "a", "before": false}, {"test": "old", "before": true}, {"test": "b", "before": false}]}]'
finding() { echo "{\"number\": $1, \"place\": \"$2\", \"status\": \"$3\", \"found\": {\"task\": $4, \"run\": $5}}"; } # finding <number> <place> <status> <task> <run>
equals "the same failure again keeps its number, a new one has none" "$(own 1 "{$runs, \"findings\": [$(finding 1 a '' 1 2)]}" | jq -c .add)" '[[1,"1"],[3,"null"]]'
equals "closes its finding that passes" "$(own 1 "{$runs, \"findings\": [$(finding 1 c '' 1 2), $(finding 2 a '' 1 2)]}" | jq -c .close)" '[1]'
equals "leaves the findings of others" "$(own 1 "{$runs, \"findings\": [$(finding 1 c fixed 1 2), $(finding 2 c '' 2 2), $(finding 3 c '' 1 1)]}")" '{"add":[[1,"null"],[3,"null"]],"close":[]}'

# End to end: the clean copy, the record, and the rerun at the base.
sample_repo
# The suite of the repository has a test that already fails before the story, and says so for each test-*.sh.
cat > test-all.sh <<'S'
fails=0
for t in test-*.sh; do
  [[ $t == test-all.sh ]] && continue
  if bash "$t" >/dev/null 2>&1; then echo "ok $t"; else echo "FAIL $t (0.$RANDOM s)"; fails=$((fails+1)); fi
done
echo "$fails failed"; [[ $fails == 0 ]]
S
echo false > test-old.sh; git add .; git commit -qm "test: a suite with an old failure"
start_sample >/dev/null
git branch feat/7-greeting; git switch -qc feat/7-greeting-task-1
run() { bash "$scripts/build/run-tests.sh" 7 "$1"; }
gives() { # gives <name> <exit code> <output> <task>
  local out code; out=$(run "$4" 2>&1); code=$?
  [[ $code == "$2" && $out == "$3" ]] && ok "$1" || bad "$1 (exit $code, expected $2: $3)" "$out"
}
gives "nothing locked" 1 "Task 1 has no locked tests." 1

# A run before the lock, so that the test is locked after the last run, to prove a problem that was already there.
change_record '.work["1"].round = 1'; report 1 run-tests >/dev/null || bad "a run before the lock"
commit_file test-greet.sh '[[ $(bash greet.sh) == Hello ]] || { echo "not ok 1 - greets"; exit 1; }' "test: greet"
jq -n --arg commit "$(git rev-parse HEAD)" '{commit: $commit, command: "bash test-greet.sh", files: ["test-greet.sh"], reason: null, supported_by: null}' > "$tmp/lock.json"
bash "$scripts/build/lock.sh" 7 1 "$tmp/lock.json"
commit_file notes.txt "greet.sh is ready"
echo 'echo Hello' > greet.sh   # right, and not committed
gives "a file that the build forgot to commit" 1 "Failed: not ok - greets" 1
check "records the run and a finding for build" record_has '.runs[-1] as $run | $run.node == "run-tests" and $run.result == "fail" and $run.checklist[0].result == "fail"
  and (.findings | length) == 1 and (.findings[0] | .place == "not ok - greets" and .sent_to == "build" and .status == "") and $run.failures[0].finding == 1'
check "does not blame the last commit for a test locked after the last run" record_has '.findings[0] | .since == null and .origin == "unknown"'
check "keeps the output" grep -q "not ok 1 - greets" .worktrees/build-7/evidence/run-tests-1-*.txt
[[ ! -e .worktrees/build-7/clean-1 && $(git worktree list | wc -l) == 1 ]] && ok "removes the clean copy" || bad "removes the clean copy" "$(git worktree list)"
change_record --arg path "$PWD" '.work["1"].worktree = $path'
echo true > test-greet.sh
gives "a locked test that changed stops it" 1 "test-greet.sh: the locked test changed.
The tests did not run, since a locked test changed." 1
git checkout -q test-greet.sh; git add greet.sh; git commit -qm "feat: greet"

git switch -q feat/7-greeting; git merge -q --no-ff -m "merge task 1" feat/7-greeting-task-1
change_record '.work.all.round = 1'
gives "the full suite, with only the old failure" 0 "Failed before the story: FAIL test-old.sh" all
check "records the old failure without a finding" record_has '.runs[-1] as $run | $run.result == "pass" and $run.failures[0].before == true and $run.failures[0].finding == null and (.findings | length) == 1'
check "blames the last commit" record_has '.runs[-1] | .failures[0].since == .commit'
finish
