#!/usr/bin/env bash
# Self-check for build/prompt.sh and build/receive.sh: run with `bash scripts/test-build-receive.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo; start_sample >/dev/null; bash "$scripts/build/brief.sh" 7
folder=$(record_dir 7)
bash "$scripts/build/worktree.sh" 7 all >/dev/null
next() { bash "$scripts/build/next.sh" 7 "$@" 2>&1; }
receive() { bash "$scripts/build/receive.sh" 7 "$@" 2>&1; }
says() { # says <name> <jq condition on the answer> <answer>
  if jq -e "$2" >/dev/null 2>&1 <<<"$3"; then ok "$1"; else bad "$1 (expected: $2)" "$3"; fi
}
has() { [[ $2 == *"$3"* ]] && ok "$1" || bad "$1 (expected: $3)" "$2"; }
fill() { # fill <task> <round> <node> [jq change]: what the agent does with its report, with every item passing
  local file=$folder/nodes/$1-$2-$3.json
  jq --arg commit "$(task_head "$(read_record 7)" "$1")" '.commit = $commit | .result = (if .node | IN("test", "build") then "done" else "pass" end)
    | .checklist |= map(.result = "pass" | .evidence = "seen") | '"${4:-.}" "$file" > "$file.new" && mv "$file.new" "$file"
}

out=$(next 1); tree=$folder/task-1
says "starts with a prompt" '.nodes[0].prompt | test("nodes/1-1-test.md")' "$out"
[[ -d $tree ]] && ok "in its worktree, which did not exist" || bad "in its worktree, which did not exist"
text=$(cat "$folder/nodes/1-1-test.md")
for part in "Issue 7, task 1, test, round 1" "briefs/1.md" "$tree" "nodes/test.md" "requirement-1" "None yet." ; do has "which has: $part" "$text" "$part"; done
has "and the report to fill in" "$(jq -c '[.task, .round, .node, (.checklist | map(.item))]' "$folder/nodes/1-1-test.json" | tr -d '\r')" '[1,1,"test",["requirement-1"'

has "refuses a report that was not filled in" "$(receive 1 test)" 'is not a result of test'
echo '[[ $(bash greet.sh) == Hello ]]' > "$tree/test-greet.sh"; fill 1 1 test '.lock = {commit, command: "bash test-greet.sh", files: ["test-greet.sh"]}'
out=$(receive 1 test); has "refuses tests without a commit" "$out" 'not committed: ?? test-greet.sh'; has "and their lock" "$out" 'does not have the file test-greet.sh'
check "and records nothing" record_has '.runs == [] and .locks == []'
( cd "$tree" && git add . && git commit -qm "test: greet" ); fill 1 1 test '.lock = {commit, command: "bash test-greet.sh", files: ["test-greet.sh"]}'
out=$(receive 1 test); bash "$scripts/build/tokens.sh" "Issue 7, task 1, test, round 1" 4100 "Issue 7, task 2, test, round 1" 5; says "then says what starts next" '.do == "start" and .nodes[0].node == "build"' "$out"
check "records the report, its tokens, and the lock" record_has '.runs[0].tokens == 4100 and .locks[0].command == "bash test-greet.sh"'
has "the next agent knows the locked tests" "$(cat "$folder/nodes/1-1-build.md")" '`bash test-greet.sh`'

# A build that changes a locked test.
( cd "$tree" && echo true > test-greet.sh && echo "echo Hello" > greet.sh && git add . && git commit -qm "feat: greet" ); fill 1 1 build
out=$(receive 1 build); has "says that a locked test changed" "$out" 'test-greet.sh: the locked test changed.'; has "and goes on" "$out" '"do": "run-tests"'
check "with the test as it was" bash "$scripts/build/check-lock.sh" 7 1
check "which passes" bash "$scripts/build/run-tests.sh" 7 1

# Fails of one report, and of two nodes.
next 1 >/dev/null; has "a review can see the change" "$(cat "$folder/nodes/1-1-review.md")" "diff $(git rev-parse feat/7-greeting) $(git rev-parse feat/7-greeting-task-1)"
fail='{result: "fail", problem: "It is rude.", breaks: "requirement-1", place: "greet.sh:1", harm: "x", since: null, send_to: "build", known: null}'
fill 1 1 review '.result = "fail" | (.checklist[] | select(.item | IN("requirement-1", "file-greet.sh"))) += '"$fail"
out=$(receive 1 review); says "wrong behavior goes back to test" '.do == "start" and .nodes[0].node == "test" and .nodes[0].findings == [1]' "$out"; fill 1 2 test; receive 1 test >/dev/null
check "with one finding for the same problem in two items" record_has '(.findings | length) == 1 and ([.runs[] | select(.node == "review") | .checklist[] | select(.finding == 1)] | length) == 2'
has "that the next agent receives" "$(cat "$folder/nodes/1-2-build.md")" "It is rude."
( cd "$tree" && echo "echo 'Hello'" > greet.sh && git commit -qam "fix: greet" ); fill 1 2 build; receive 1 build >/dev/null; bash "$scripts/build/run-tests.sh" 7 1; next 1 >/dev/null
touch "$tree/left.txt"; fill 1 2 review '.closed = [{finding: 1, status: "fixed", evidence: "read it"}]'
has "refuses a review that left a file" "$(receive 1 review)" 'not committed: ?? left.txt'; rm "$tree/left.txt"
out=$(receive 1 review); says "passes" '.do == "passed"' "$out"; check "and closes the finding" record_has '.findings[0] | .status == "fixed" and .status_evidence == "read it"'
check "joins" bash "$scripts/build/join.sh" 7 1

# Verification has a copy only for it, and its problem can be the one of the review.
next 2 >/dev/null; tree=$folder/task-2
( cd "$tree" && echo '[[ $(bash greet.sh Ana) == *Ana ]]' > test-name.sh && git add . && git commit -qm "test: name" ); fill 2 1 test '.lock = {commit, command: "bash test-name.sh", files: ["test-name.sh"]}'; receive 2 test >/dev/null
( cd "$tree" && echo 'echo "Hello $1"' > greet.sh && git commit -qam "feat: name" ); fill 2 1 build; receive 2 build >/dev/null; bash "$scripts/build/run-tests.sh" 7 2; out=$(next 2)
says "both at once" '[.nodes[].node] == ["verify", "review"]' "$out"
bash "$scripts/build/tokens.sh" "Issue 7, task 2, verify, round 1" 900 "Issue 7, task 2, review, round 1" 800
copy=$folder/verify-2-1; [[ $(git -C "$copy" rev-parse HEAD) == $(git rev-parse feat/7-greeting-task-2) ]] && ok "a clean copy" || bad "a clean copy"
[[ $(cd "$folder/tools" && npm prefix | tr -d '\r' | tr '\\' /) == */build-7/tools ]] && ok "npm installs tools in their folder" || bad "npm installs tools in their folder"
fill 2 1 verify '.result = "fail" | (.checklist[] | select(.item == "scenario-2.1")) += '"$fail"' + {breaks: "scenario-2.1", place: "the command"}'
says "waits for the review" '.do == "wait"' "$(receive 2 verify)"
fill 2 1 review '.result = "fail" | (.checklist[] | select(.item | IN("scenario-2.1", "requirement-2"))) += '"$fail"' | (.checklist[] | select(.item == "scenario-2.1")).breaks = "scenario-2.1"'
out=$(receive 2 review); has "asks whether it is the same problem" "$out" "Finding 2, in the command: It is rude."
check "keeps tokens that came before the report" record_has '[.runs[-2:][].tokens] == [900, 800]'
number=$(read_record 7 | jq '.runs[-1].number' | tr -d '\r')
bash "$scripts/build/record-fail.sh" 7 "$number" scenario-2.1 2 >/dev/null; check "records each fail that is the same" record_has '(.findings | length) == 2 and ([.runs[-1].checklist[] | select(.finding == 2)] | length) == 2' says "and goes on with one" '.nodes[0].node == "test" and .nodes[0].findings == [2]' "$(next 2)"
finish
