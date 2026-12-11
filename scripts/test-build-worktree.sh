#!/usr/bin/env bash
# Self-check for build/worktree.sh and build/join.sh: run with `bash scripts/test-build-worktree.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo
git init -q --bare "$tmp/origin.git"; git remote add origin "$tmp/origin.git"; git push -q origin main; git remote set-head origin main
start_sample >/dev/null
folder=$(record_dir 7)
tree() { bash "$scripts/build/worktree.sh" 7 "$1"; }
join() { bash "$scripts/build/join.sh" 7 "$1"; }
refuses() { # refuses <name> <text> <command...>
  local out; if out=$("${@:3}" 2>&1) || [[ $out != *"$2"* ]]; then bad "$1 (expected: $2)" "$out"; else ok "$1"; fi
}
is() { [[ $2 == "$3" ]] && ok "$1" || bad "$1 (expected: $3)" "$2"; }
list() { bash "$scripts/build/tasks.sh" 7; sed '1,2d' "$folder/tasks.md" | paste -sd '|'; }
at() { change_record --arg t "$1" --arg s "$2" '.work[$t] += {state: "running", round: 1, step: $s}'; }
passed() { change_record --arg t "$1" --arg c "$(git -C "$(tree "$1")" rev-parse HEAD)" '.work[$t] += {state: "passed", round: 1, step: "join", passed: $c}'; }
put() { ( cd "$1" && commit_file "$2" "$3" ); } # put <worktree> <file> <text>
one="1. Print the greeting" two="2. Greet by name"

refuses "a task before the feature branch exists" 'feat/7-greeting does not exist' tree 1
is "creates the feature branch" "$(tree all)" "$folder/feature"
is "from where the run started" "$(git rev-parse feat/7-greeting)" "$(read_record 7 | jq -r .base | tr -d '\r')"
is "creates the worktree of a task" "$(tree 1)" "$folder/task-1"
is "on its own branch" "$(git -C "$folder/task-1" symbolic-ref --short HEAD)" "feat/7-greeting-task-1"
check "records the path" record_has '.work["1"].worktree | endswith(".worktrees/build-7/task-1")'
put "$folder/task-1" greet.sh "echo Hello"
change_record '.work["1"].round = 1'
is "finds it again, with its work" "$(tree 1)$(cat "$folder/task-1/greet.sh")" "$folder/task-1echo Hello"
tree 2 >/dev/null
[[ -z $(git status --porcelain) ]] && ok "the main checkout stays clean" || bad "the main checkout stays clean" "$(git status --porcelain)"
refuses "a task that does not exist" 'The run has no task "9"' tree 9

# The progress of two tasks, where the second conflicts with the first.
for step in "test|testing" "build|building" "run-tests|running tests" "check|verifying and reviewing"; do
  at 1 "${step%|*}"; is "tasks.md: ${step#*|}" "$(list)" "- [ ] $one (${step#*|})|- [ ] $two"
done
refuses "a task that did not pass" 'did not pass on its last commit' join 1
passed 1; is "tasks.md: joining is not marked" "$(list)" "- [ ] $one (joining)|- [ ] $two"
git -C "$folder/task-1" commit -q --allow-empty -m "chore: late"
refuses "a commit after it passed" 'did not pass on its last commit' join 1
passed 1; check "joins" join 1
is "tasks.md: marked when it joins" "$(list)" "- [x] $one|- [ ] $two"
is "with a merge commit" "$(git log -1 --format='%s %P' feat/7-greeting | wc -w)" "9"
check "records the commit" record_has '.work["1"] | .state == "joined" and .joined == "'"$(git rev-parse feat/7-greeting)"'"'
is "pushes only the feature branch" "$(git ls-remote --heads origin | sed 's|.*/heads/||' | paste -sd ' ')" "feat/7-greeting main"

at 2 build; put "$folder/task-2" greet.sh 'echo "Hello $1"'; passed 2
before=$(git rev-parse feat/7-greeting)
refuses "a conflict" 'conflicts with the feature branch in: greet.sh' join 2
is "leaves the feature branch as it was" "$(git rev-parse feat/7-greeting)$(git -C "$folder/feature" status --porcelain)" "$before"
check "goes back to build" record_has '.work["2"] | .state == "running" and .step == "conflict" and .passed == null'
is "tasks.md: a conflict does not mark it" "$(list)" "- [x] $one|- [ ] $two (solving a conflict)"
( cd "$folder/task-2" && ! git merge -q feat/7-greeting >/dev/null 2>&1 && echo 'echo "Hello $1"' > greet.sh && git commit -qam "fix: solve the conflict" )
passed 2; git remote set-url origin "$tmp/gone.git"
out=$(join 2 2>&1) && [[ $out == *"could not be pushed"* ]] && ok "joins without the network, and says so" || bad "joins without the network, and says so" "$out"
is "tasks.md: both marked" "$(list)" "- [x] $one|- [x] $two"
git remote set-url origin "$tmp/origin.git"

# The issue comes back: the same feature branch, and task branches that start from it again.
put "$folder/task-2" left.txt "not joined"; left=$(git rev-parse --short feat/7-greeting-task-2)
git push -q origin feat/7-greeting
change_record '.ended = {at: "x", how: "returned", finished: false}'; start_sample >/dev/null
is "keeps the feature branch" "$(tree all)$(cat "$folder/feature/greet.sh")" "$folder/feature"'echo "Hello $1"'
tree 1 >/dev/null; tree 2 >/dev/null
is "a task starts from it again" "$(git rev-parse feat/7-greeting-task-1 feat/7-greeting-task-2 | sort -u)" "$(git rev-parse feat/7-greeting)"
is "what did not join is kept under another name" "$(git show "feat/7-greeting-task-2-$left:left.txt")" "not joined"
rm -rf "$folder"; git worktree prune; git branch -q -D feat/7-greeting
start_sample >/dev/null; tree all >/dev/null
is "on another machine, it starts from the pushed branch" "$(git rev-parse feat/7-greeting)" "$(git rev-parse origin/feat/7-greeting)"
finish
