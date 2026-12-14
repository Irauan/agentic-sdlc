#!/usr/bin/env bash
# Self-check for build/lock.sh, build/check-lock.sh and their rules, build/lock.jq and build/check-lock.jq: run with `bash scripts/test-build-lock.sh`.
# The rules are tested on the .jq files with data in memory; the facts from git and the record go through the scripts in a repository.
source "$(dirname "$0")/test-build-start.sh"

# Unit tests of lock.jq: no repository, one jq per case.
c1=1111111111111111111111111111111111111111 c2=2222222222222222222222222222222222222222
run='{"issue": 7, "tasks": [{"number": 1, "checks": [{"citation": {"kind": "requirement", "id": 1}}, {"citation": null}]}], "locks": []}'
# What task 1 locked first: test-greet.sh with hash h1, and two manual checks.
first_lock='{"task": 1, "commit": "'$c1'", "command": "bash test-greet.sh", "files": [{"path": "test-greet.sh", "hash": "h1"}],
  "checks": ["The greeting is polite.", "It fits on one line."], "checks_hash": "k1", "reason": null, "supported_by": null, "corrections": []}'
again='.reason = "It was wrong." | .supported_by = "requirement-1"'
decide() { # decide <task> <jq change of the record> <jq change of the lock> <checks> [path hash]...: what lock.jq prints
  printf '%s\n' "$(jq "$2" <<<"$run")" \
    "$(jq -n --arg commit "$c2" '{commit: $commit, command: "bash test-greet.sh", files: ["test-greet.sh"], reason: null, supported_by: null, corrections: []}' | jq "$3")" \
    | jq -cs -f "$scripts/build/lock.jq" --arg task "$1" --arg checks "$4" --arg checks_hash k2 --args "${@:5}" | tr -d '\r'
}
refused() { # refused <name> <problem> <arguments of decide>
  local out; out=$(decide "${@:3}" 2>&1); [[ $out == '{"problems":'*"$2"* ]] && ok "$1" || bad "$1 (expected: $2)" "$out"
}
locked() { # locked <name> <jq condition about the record> <arguments of decide>
  local out; out=$(decide "${@:3}" 2>&1); jq -e "$2" >/dev/null 2>&1 <<<"$out" && ok "$1" || bad "$1" "$out"
}
checks=$'The greeting is polite.\nIt fits on one line.'
locked "locks the tests and the manual checks" '.locks == [{task: 1, commit: "'$c2'", command: "bash test-greet.sh", files: [{path: "test-greet.sh", hash: "h"}],
  checks: ["The greeting is polite.", "It fits on one line."], checks_hash: "k2", reason: null, supported_by: null, corrections: []}]' 1 . . "$checks" test-greet.sh h
locked "the whole issue keeps its task as text" '.locks[0].task == "all"' all . . "$checks" test-greet.sh h
refused "a file that the commit does not have" 'The commit does not have the file test-other.sh.' 1 . '.files += ["test-other.sh"]' "$checks" test-greet.sh h test-other.sh ""
refused "no command" 'The command that runs the locked tests is missing.' 1 . '.command = null' "$checks" test-greet.sh h
refused "no command, as blanks" 'The command that runs the locked tests is missing.' 1 . '.command = " "' "$checks" test-greet.sh h
locked "locks only manual checks" '.locks[0] | .files == [] and .command == null' all . '.files = [] | .command = null' "$checks"
refused "nothing to lock" 'There is no test file and no \"Check:\" line' all . '.files = [] | .command = null' ""

with_first=".locks = [$first_lock]"
refused "locking again without a reason" 'Task 1 already locked test-greet.sh; say the reason to lock again.' 1 "$with_first" '.supported_by = "requirement-1"' "$checks" test-greet.sh h
refused "locking again without a requirement" 'Task 1 already locked test-greet.sh; say the requirement or scenario' 1 "$with_first" '.reason = "It was wrong."' "$checks" test-greet.sh h
refused "locking again other files without a reason" 'Task 1 already has locked tests; say the reason to lock again.' 1 "$with_first" '.files = ["test-name.sh"]' "$checks" test-name.sh h
refused "a requirement that does not exist" 'say the requirement or scenario' 1 "$with_first" '.reason = "It was wrong." | .supported_by = "requirement-9"' "$checks" test-greet.sh h
refused "a manual check that disappeared" 'The manual check \"It fits on one line.\" is no longer in the commit' 1 "$with_first" "$again" 'The greeting is polite.' test-greet.sh h
refused "a correction without its parts" 'A correction needs \"what\", \"old\", and \"new\".' 1 "$with_first" "$again"' | .corrections = [{what: "x", old: "It fits on one line."}]' 'The greeting is polite.' test-greet.sh h
locked "locks again with a reason, a requirement and the corrections" '.locks | length == 2 and .[1].reason == "It was wrong." and .[1].corrections[0].old == "It fits on one line."' \
  1 "$with_first" "$again"' | .corrections = [{what: "check", old: "It fits on one line.", new: "none"}]' 'The greeting is polite.' test-greet.sh h
locked "locks a test as deleted, since it was locked" '.locks[1].files == [{path: "test-greet.sh", hash: null}]' 1 "$with_first" "$again" "$checks" test-greet.sh ""
refused "a later lock without the command of the tests still locked" 'The command that runs the locked tests is missing.' 1 "$with_first" "$again"' | .files = [] | .command = null' "$checks"
locked "a later lock without a command, after the tests were deleted" '.locks | length == 2' 1 "$with_first | .locks[0].files[0].hash = null" "$again"' | .files = [] | .command = null' "$checks"
refused "the first lock of another task on a locked file" 'Task 1 already locked test-greet.sh; say the reason' 2 "$with_first" . "$checks" test-greet.sh h
locked "the first lock of another task on other files" '.locks[1].task == 2' 2 "$with_first" '.files = ["test-name.sh"]' "$checks" test-name.sh h

# Unit tests of check-lock.jq: the facts are lines with tabs, as check-lock.sh gathers them.
changes() { printf '%s\n' "$@" | tr ' ' '\t' | jq -rnR -f "$scripts/build/check-lock.jq" | tr -d '\r'; }
says() { # says <name> <change, or empty for none> <fact line, with spaces for tabs>...
  local out; out=$(changes "${@:3}" 2>&1); [[ $out == "$2" ]] && ok "$1" || bad "$1 (expected: ${2:-nothing})" "$out"
}
b64() { printf '%s' "$1" | base64 -w0; }
polite=$(b64 'The greeting is polite.')
says "the manual checks are the ones of the commit" "" "lock $c1 yes k1 k1 $polite $polite"
says "only newlines at the end differ in the manual checks" "" "lock $c1 yes k1 k1 $(b64 $'The greeting is polite.\n') $polite"
says "the commit left the branch" "The commit $c1, which locked the tests, is not on the branch any more." "lock $c1 no"
says "the hash of the manual checks changed" "The manual checks in the record are not the ones of commit $c1." "lock $c1 yes k1 k2 $polite $polite"
says "a manual check changed" "The manual checks in the record are not the ones of commit $c1." "lock $c1 yes k1 k1 $(b64 Anything.) $polite"
says "nothing changed" "" "file test-greet.sh h1 $c1 h1 h1 h1"
says "nothing changed, without a worktree" "" "file test-greet.sh h1 $c1 h1 h1 "
says "a test changed and not committed" "test-greet.sh: the locked test changed." "file test-greet.sh h1 $c1 h1 h1 h2"
says "a test deleted and not committed" "test-greet.sh: the locked test was deleted or renamed." "file test-greet.sh h1 $c1 h1 h1 deleted"
says "a test changed" "test-greet.sh: the locked test changed." "file test-greet.sh h1 $c1 h1 h2 "
says "a test deleted or renamed" "test-greet.sh: the locked test was deleted or renamed." "file test-greet.sh h1 $c1 h1 deleted "
says "only the recorded hash changed" "test-greet.sh: the hash in the record is not the one of commit $c1." "file test-greet.sh h2 $c1 h1 h1 h1"
says "the test and its recorded hash changed" "test-greet.sh: the hash in the record is not the one of commit $c1."$'\n'"test-greet.sh: the locked test changed." \
  "file test-greet.sh h2 $c1 h1 h2 h2"
says "a test locked as deleted" "" "file test-greet.sh deleted $c1 deleted deleted "
says "another task brought the file back" "test-greet.sh: the locked test changed." "file test-greet.sh deleted $c1 deleted h1 "
says "the locks come before the files" "The commit $c1, which locked the tests, is not on the branch any more."$'\n'"test-greet.sh: the locked test changed." \
  "lock $c1 no" "file test-greet.sh h1 $c1 h1 h2 "

# End to end: the facts from git and the record, through lock.sh and check-lock.sh in a repository.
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

commit_file test-greet.sh $'one\ntwo' $'test: greet\n\nCheck: The greeting is polite.\nCheck: It fits on one line.'
first=$(git rev-parse HEAD)
refuses "lock.sh: a file that the commit does not have, and the record stays" 'does not have the file test-other.sh' 1 '.files += ["test-other.sh"]'
refuses "lock.sh: a commit of another branch" 'is not on the branch' 2 .
check "lock.sh: locks the tests and the manual checks" lock 1 .
check "lock.sh: records the hash and the checks" record_has '.locks[0] | .task == 1 and .checks == ["The greeting is polite.", "It fits on one line."]
  and .files == [{path: "test-greet.sh", hash: "'"$(printf 'one\ntwo\n' | sha256sum | cut -d' ' -f1)"'"}]'
printf 'one\r\ntwo\r\n' > test-greet.sh; git commit -qam "chore: line endings"; same "check-lock.sh: only the line endings differ, in the commit and the worktree"
echo weaker > test-greet.sh; differs "check-lock.sh: a test changed and not committed" 'test-greet.sh: the locked test changed.'
git checkout -q -- test-greet.sh
git rm -q test-greet.sh; git commit -qm "feat: delete"; differs "check-lock.sh: a test deleted" 'test-greet.sh: the locked test was deleted or renamed.'
git reset -q --hard HEAD~1
change_record '.locks[0].checks[0] = "Anything."'; differs "check-lock.sh: a manual check changed" 'The manual checks in the record are not the ones of commit'
change_record '.locks[0].checks[0] = "The greeting is polite."'
git reset -q --hard "$first~1"; differs "check-lock.sh: the commit left the branch" 'is not on the branch any more'
git reset -q --hard "$first"

commit_file test-greet.sh $'one\nthree' $'test: correct\n\nCheck: The greeting is polite.'
check "lock.sh: locks again" lock 1 "$again | .corrections = [{what: \"check\", old: \"It fits on one line.\", new: \"none\"}]"
same "check-lock.sh: the newest lock counts"

# The whole issue, on the feature branch, with the locks of every task.
cd "$main" || exit 1
git switch -q feat/7-greeting; git merge -q --no-ff -m "merge task 1" feat/7-greeting-task-1
same "check-lock.sh: the whole issue" all
git commit -q --allow-empty -m $'test: only manual\n\nCheck: It looks right.'
check "lock.sh: locks only manual checks, for the whole issue" lock all '.files = [] | .command = null'
same "check-lock.sh: only manual checks" all
finish
