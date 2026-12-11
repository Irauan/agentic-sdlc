#!/usr/bin/env bash
# Self-check for build/lock.sh and build/check-lock.sh: run with `bash scripts/test-build-lock.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo; start_sample >/dev/null
git branch feat/7-greeting; git branch feat/7-greeting-task-2
git worktree add -q -b feat/7-greeting-task-1 "$tmp/task-1" feat/7-greeting
change_record --arg path "$tmp/task-1" '.work["1"].worktree = $path'
main=$PWD; cd "$tmp/task-1" || exit 1

lock() { # lock <task> <jq change>: locks what the last commit has, after the change
  jq -n --arg commit "$(git rev-parse HEAD)" '{commit: $commit, command: "bash test-greet.sh", files: ["test-greet.sh"], reason: null, supported_by: null, corrections: []}
    | '"$2" > "$tmp/lock.json" && bash "$scripts/build/lock.sh" 7 "$1" "$tmp/lock.json"
}
refuses() { # refuses <name> <problem> <task> <jq change>
  local before out; before=$(read_record 7)
  if out=$(lock "$3" "$4" 2>&1) || [[ $out != *"$2"* || $(read_record 7) != "$before" ]]; then bad "$1 (expected: $2)" "$out"; else ok "$1"; fi
}
same() { check "$1" bash "$scripts/build/check-lock.sh" 7 "${2:-1}"; }
differs() { # differs <name> <text> [task]
  local out; if out=$(bash "$scripts/build/check-lock.sh" 7 "${3:-1}" 2>&1) || [[ $out != *"$2"* ]]; then bad "$1 (expected: $2)" "$out"; else ok "$1"; fi
}
reset_record() { save_record 7 "$locked"; }

commit_file test-greet.sh $'one\ntwo' $'test: greet\n\nCheck: The greeting is polite.\nCheck: It fits on one line.'
first=$(git rev-parse HEAD)
refuses "a file that the commit does not have" 'does not have the file test-other.sh' 1 '.files += ["test-other.sh"]'
refuses "no command" 'The command that runs the locked tests is missing' 1 '.command = null'
refuses "a commit of another branch" 'is not on the branch' 2 .
refuses "a commit that does not exist" 'is not on the branch' 1 '.commit = "0000000000000000000000000000000000000000"'
check "locks the tests and the manual checks" lock 1 .
check "records the hash and the checks" record_has '.locks[0] | .task == 1 and .checks == ["The greeting is polite.", "It fits on one line."]
  and .files == [{path: "test-greet.sh", hash: "'"$(printf 'one\ntwo\n' | sha256sum | cut -d' ' -f1)"'"}]'
locked=$(read_record 7)
same "nothing changed"
printf 'one\r\ntwo\r\n' > test-greet.sh; same "only the line endings differ in the worktree"
git add . 2>/dev/null; git commit -qm "chore: line endings"; same "only the line endings differ in the commit"
commit_file greet.sh Hello; same "another file changed"

echo weaker > test-greet.sh; differs "a test changed and not committed" 'test-greet.sh: the locked test changed.'
git commit -qam "feat: cheat"; differs "a test changed" 'test-greet.sh: the locked test changed.'
change_record --arg hash "$(text_hash < test-greet.sh)" '.locks[0].files[0].hash = $hash'
differs "the test and its recorded hash changed" 'the hash in the record is not the one of commit'
git reset -q --hard HEAD~1; differs "only the recorded hash changed" 'the hash in the record is not the one of commit'
reset_record; same "back to the locked test"
git rm -q test-greet.sh; git commit -qm "feat: delete"; differs "a test deleted" 'test-greet.sh: the locked test was deleted or renamed.'
git reset -q --hard HEAD~1
git mv test-greet.sh test-hello.sh; git commit -qm "feat: rename"; differs "a test renamed" 'test-greet.sh: the locked test was deleted or renamed.'
git reset -q --hard HEAD~1
change_record '.locks[0].checks[0] = "Anything."'; differs "a manual check changed" 'The manual checks in the record are not the ones of commit'
reset_record
git reset -q --hard "$first~1"; differs "the commit left the branch" 'is not on the branch any more'
git reset -q --hard "$first"

commit_file test-greet.sh $'one\nthree' $'test: correct\n\nCheck: The greeting is polite.'
refuses "locking again without a reason" 'say the reason' 1 '.supported_by = "requirement-1"'
refuses "locking again without a requirement" 'say the requirement' 1 '.reason = "It was wrong."'
refuses "a requirement that does not exist" 'say the requirement' 1 '.reason = "It was wrong." | .supported_by = "requirement-9"'
again='.reason = "It was wrong." | .supported_by = "requirement-1"'
refuses "a manual check that disappeared" '"It fits on one line." is no longer' 1 "$again"
refuses "a correction without its parts" 'A correction needs' 1 "$again | .corrections = [{what: \"x\", old: \"It fits on one line.\"}]"
check "locks again with both" lock 1 "$again | .corrections = [{what: \"check\", old: \"It fits on one line.\", new: \"none\"}, {what: \"test-greet.sh:2\", old: \"two\", new: \"three\"}]"
same "the newest lock counts"
git rm -q test-greet.sh; git commit -qm $'test: drop\n\nCheck: The greeting is polite.'
check "locks a test as deleted" lock 1 "$again"
same "a test deleted with a reason"
final=$(read_record 7)

change_record '.locks = [.locks[0]]'; commit_file test-greet.sh $'one\ntwo' $'test: checks only\n\nCheck: The greeting is polite.\nCheck: It fits on one line.'
refuses "a later lock without the command of the tests still locked" 'The command that runs the locked tests is missing' 1 "$again | .files = [] | .command = null"
git branch -f feat/7-greeting-task-2
refuses "the first lock of another task on a locked file" 'Task 1 already locked test-greet.sh; say the reason' 2 .
git reset -q --hard HEAD~1; change_record --argjson old "$final" '.locks = $old.locks'

# The whole issue, on the feature branch, with the locks of every task.
cd "$main" || exit 1
git switch -q feat/7-greeting; git merge -q --no-ff -m "merge task 1" feat/7-greeting-task-1
same "the whole issue" all
commit_file test-greet.sh back; differs "another task brought the file back" 'test-greet.sh: the locked test changed.' all
git reset -q --hard HEAD~1; git commit -q --allow-empty -m $'test: only manual\n\nCheck: It looks right.'
check "locks only manual checks, for the whole issue" lock all '.files = [] | .command = null'
same "only manual checks" all
git commit -q --allow-empty -m "test: nothing"
refuses "nothing to lock" 'There is no test file' all ".files = [] | $again"
finish
