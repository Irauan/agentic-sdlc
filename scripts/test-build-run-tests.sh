#!/usr/bin/env bash
# Self-check for build/run-tests.sh: run with `bash scripts/test-build-run-tests.sh`.
source "$(dirname "$0")/test-build-start.sh"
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
echo false > test-old.sh; echo "! grep -qs layer greet.sh" > layers.sh; git add .; git commit -qm "test: a suite with an old failure"
start_sample >/dev/null
git branch feat/7-greeting; git switch -qc feat/7-greeting-task-1
run() { bash "$scripts/build/run-tests.sh" 7 "$1"; }
gives() { # gives <name> <exit code> <output> <task>
  local out code; out=$(run "$4" 2>&1); code=$?
  [[ $code == "$2" && $out == "$3" ]] && ok "$1" || bad "$1 (exit $code, expected $2: $3)" "$out"
}
gives "nothing locked" 1 "Task 1 has no locked tests." 1

commit_file test-greet.sh '[[ $(bash greet.sh) == Hello ]] || { echo "not ok 1 - greets"; exit 1; }' "test: greet"
jq -n --arg commit "$(git rev-parse HEAD)" '{commit: $commit, command: "bash test-greet.sh", files: ["test-greet.sh"], reason: null, supported_by: null}' > "$tmp/lock.json"
bash "$scripts/build/lock.sh" 7 1 "$tmp/lock.json"
begin 1 test 1; report 1 test >/dev/null
begin 1 build 1; commit_file notes.txt "greet.sh is ready"; report 1 build >/dev/null
echo 'echo Hello' > greet.sh   # right, and not committed
gives "a file that the build forgot to commit" 1 "Failed: not ok - greets" 1
check "records the run and a finding for build" record_has '.runs[-1] as $run | $run.node == "run-tests" and $run.result == "fail" and $run.checklist[0].result == "fail"
  and (.findings | length) == 1 and (.findings[0] | .place == "not ok - greets" and .sent_to == "build" and .introduced.run == 2 and .origin == "new" and .status == "")
  and $run.failures[0].finding == 1'
check "keeps the output" grep -q "not ok 1 - greets" .worktrees/build-7/evidence/run-tests-1-*.txt
change_record '.work["1"].round = 2'
gives "the same failure again" 1 "Failed: not ok - greets" 1
check "keeps its number" record_has '(.findings | length) == 1 and .runs[-1].failures[0].finding == 1'
begin 1 build 2 '[1]'; git add .; git commit -qm "feat: greet"; report 1 build >/dev/null
gives "only the task's tests run, and pass" 0 "" 1
check "closes its finding" record_has '.runs[-1].number as $run | (.findings[0] | .status == "fixed" and .status_run == $run and .attempts == 1) and .runs[-1].result == "pass"'
[[ ! -e .worktrees/build-7/clean-1 && $(git worktree list | wc -l) == 1 ]] && ok "removes the clean copy" || bad "removes the clean copy" "$(git worktree list)"
change_record --arg path "$PWD" '.work["1"].worktree = $path'
echo true > test-greet.sh
gives "a locked test that changed stops it" 1 "test-greet.sh: the locked test changed.
The tests did not run, since a locked test changed." 1
git checkout -q test-greet.sh

# A test locked after the last run, to prove a problem that was already there.
commit_file test-more.sh 'echo "FAIL greets twice"; false' "test: more"
jq -n --arg commit "$(git rev-parse HEAD)" '{commit: $commit, command: "bash test-greet.sh && bash test-more.sh", files: ["test-more.sh"], reason: "Proves a finding.", supported_by: "requirement-1"}' > "$tmp/lock.json"
bash "$scripts/build/lock.sh" 7 1 "$tmp/lock.json" || bad "locks one more test"
gives "a test locked after the last run" 1 "Failed: FAIL greets twice" 1
check "does not blame the last commit for it" record_has '.findings[-1] | .since == null and .origin == "unknown"'
change_record '.findings |= .[:1] | .locks |= .[:1]'; git reset -q --hard HEAD~1

git switch -q feat/7-greeting; git merge -q --no-ff -m "merge task 1" feat/7-greeting-task-1
change_record '.work.all.round = 1'
gives "the full suite, with only the old failure" 0 "Failed before the story: FAIL test-old.sh" all
check "records the old failure without a finding" record_has '.runs[-1] as $run | $run.result == "pass" and $run.failures[0].before == true and $run.failures[0].finding == null and (.findings | length) == 1'
check "says that the architecture was not checked" record_has '.runs[-1].checklist[] | select(.item == "done-4") | .evidence | test("The architecture was not checked")'
commit_file test-new.sh false
gives "a new failure next to the old one" 1 "Failed: FAIL test-new.sh
Failed before the story: FAIL test-old.sh" all
check "has a finding for the new one only" record_has '(.findings | length) == 2 and .findings[1].place == "FAIL test-new.sh" and .findings[1].breaks == "done-4"'
git reset -q --hard HEAD~1
commit_file greet.sh "echo Hello # the wrong layer"
change_record '.commands.architecture = "bash layers.sh"'
gives "architecture tests that fail without naming one" 1 "Failed before the story: FAIL test-old.sh
Failed: bash layers.sh" all
change_record '.commands = {tests: null, architecture: null, start: null}'
gives "without a suite, the locked tests run" 0 "" all
finish
