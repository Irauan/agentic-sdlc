#!/usr/bin/env bash
# Self-check for build/prompt.sh, build/receive.sh, build/report.jq, build/same-finding.jq and build/restore.jq: run with `bash scripts/test-build-receive.sh`.
# The rules are tested on the .jq files with records in memory; the rest goes through the scripts in a repository.
source "$(dirname "$0")/test-build-start.sh"

# Unit tests of report.jq: no repository, one jq per case, with a record where task 2 runs its verification and its review at $head.
head=2222222222222222222222222222222222222222
run='{findings: [{number: 1, status: "", sent_to: "build", attempts: 0}], questions: [], locks: [{task: 2}], runs: [],
  work: {"2": {round: 1, active: [{node: "verify", round: 1, findings: [], from: $head, started_at: "s", tokens: 900},
    {node: "review", round: 1, findings: [1], from: $head, started_at: "s", tokens: null}]}}}'
filled='{task: 2, round: 1, node: $node, commit: $head, result: "pass", checklist: [{item: "requirement-2", result: "pass", evidence: "seen"}]}'
judge() { # judge <node> <jq change of the report> [jq change of the record]: what report.jq answers
  printf '%s\n' "$(jq -n --arg head "$head" "$run | ${3:-.}")" '[{"item": "requirement-2"}]' "$(jq -n --arg head "$head" --arg node "$1" "$filled | $2")" '[]' '[]' \
    | jq -s -f "$scripts/build/report.jq" --arg task 2 --arg node "$1" --arg head "$head" --arg now N | tr -d '\r'
}
refused() { # refused <name> <problem> <arguments of judge>
  local out; out=$(judge "${@:3}" 2>&1); jq -e --arg p "$2" '.problems // [] | any(contains($p))' >/dev/null <<<"$out" && ok "$1" || bad "$1 (expected: $2)" "$out"
}
recorded() { # recorded <name> <jq condition on the new run> <arguments of judge>
  local out; out=$(judge "${@:3}" 2>&1); jq -e ".record.runs[-1] | $2" >/dev/null <<<"$out" && ok "$1" || bad "$1 (expected: $2)" "$out"
}
closes1='.closed = [{finding: 1, status: "fixed", evidence: "read it"}]'
recorded "a complete report is recorded" '.number == 1 and .node == "verify" and .tokens == 900' verify .
refused "refuses a report that was not filled in" '"" is not a result of verify' verify '.result = "" | .checklist[0] |= {item}'
refused "an item that was not answered" 'The item requirement-2 was not answered.' verify '.checklist = []'
refused "a fail that is not sent" 'is not sent to test or build' verify '.result = "fail" | .checklist[0] += {result: "fail", problem: "p", breaks: "b", place: "x", harm: "h", since: null}'
refused "a pass with an item that failed" 'The result is pass, and an item failed.' verify '.checklist[0] += {result: "fail", problem: "p", breaks: "b", place: "x", harm: "h", since: null, send_to: "build"}'
refused "a review that does not say whether a finding is still there" 'whether finding 1 is still there' review .
recorded "closes what the review received" '.closed[0].finding == 1' review "$closes1"
refused "a finding closed by a node that did not receive it" 'was not received by the node' verify "$closes1"
refused "a report of another commit" 'and the branch is at' verify '.commit = "1111111111111111111111111111111111111111"'
refused "only test can lock" 'Only test can lock.' verify '.lock = {}'
recorded "keeps tokens that came before the report" '.tokens == 900' verify '.tokens = null'
recorded "and takes the tokens of the report" '.tokens == 5' verify '.tokens = 5'
recorded "a fail gets its finding later" '.checklist[0].finding == null' review "$closes1"' | .result = "fail" | .checklist[0] += {result: "fail", problem: "p", evidence: "e", breaks: "b", place: "x", harm: "h", since: null, send_to: "build", finding: 3}'

# Unit tests of same-finding.jq: which finding a fail of run 5, in round 2 of task 2, is.
fail='{result: "fail", problem: "It is rude.", breaks: "requirement-2", place: "greet.sh:1", finding: null}'
finding='{number: 2, status: "", problem: "It is rude.", breaks: "requirement-2", place: "the command", found: {task: 2, round: 2, run: 4}}'
match() { # match <jq change of the record> [skip]: what same-finding.jq answers
  jq -cn "{findings: [$finding], runs: [{number: 5, round: 2, checklist: [$fail + {item: \"requirement-2\"}, {item: \"scenario-2.1\", result: \"pass\"}]}]} | $1" \
    | jq -c --argjson run 5 --arg task 2 --argjson skip "${2:-[]}" "$same_fails$(<"$scripts/build/same-finding.jq")" | tr -d '\r'
}
matches() { # matches <name> <jq condition on the answer> <arguments of match>
  local out; out=$(match "${@:3}" 2>&1); jq -e "$2" >/dev/null 2>&1 <<<"${out:-null}" && ok "$1" || bad "$1 (expected: $2)" "$out"
}
matches "asks whether it is the same problem" '.number == null and .alike == ["  - Finding 2, in the command: It is rude."]' .
matches "a fail in the place of a finding is that finding" '.number == 2 and .items == ["requirement-2"]' '.findings[0].place = "greet.sh:1"'
matches "a fail that names its finding is that finding" '.number == 7' '.runs[0].checklist[0].known = 7'
matches "one finding for the same problem in two items" '.items == ["requirement-2", "scenario-2.1"] and .fail == "- requirement-2, scenario-2.1, in greet.sh:1: It is rude."' ".runs[0].checklist[1] += $fail"
matches "a fail elsewhere of the same thing is not the same problem" '.items == ["requirement-2"]' ".runs[0].checklist[1] += $fail + {place: \"x\", breaks: \"y\"}"
matches "a finding of an earlier round is not asked" '.number == null and .alike == []' '.findings[0].found.round = 1'
matches "nor one of the same report" '.alike == []' '.findings[0].found.run = 5'
matches "nor a finding that is closed" '.number == null and .alike == []' '.findings[0].status = "fixed" | .findings[0].place = "greet.sh:1"'
matches "nor one of another task" '.number == null and .alike == []' '.findings[0].found.task = 1 | .findings[0].place = "greet.sh:1"'
matches "a recorded fail is left alone" '. == null' '.runs[0].checklist[0].finding = 2'
matches "and so is one the session decides" '. == null' . '["requirement-2"]'

# Unit tests of restore.jq: which locked files a build's change is undone to, for task 1.
locks='{locks: [{task: 1, commit: "c1", files: [{path: "a.sh", hash: "h1"}, {path: "b.sh", hash: "h2"}]}, {task: 2, commit: "c2", files: [{path: "c.sh", hash: "h3"}]}]}'
restores() { # restores <name> <expected lines, joined by ","> <jq change of the record> [task]
  local out; out=$(jq -nr "$locks | $3" | jq -r --arg task "${4:-1}" -f "$scripts/build/restore.jq" | tr -d '\r' | tr '\t' ' ' | paste -sd ,)
  [[ $out == "$2" ]] && ok "$1" || bad "$1 (expected: $2)" "$out"
}
restores "each file of the task's lock, at its commit" "a.sh c1 h1,b.sh c1 h2" .
restores "the last lock of a file wins" "a.sh c3 h4,b.sh c1 h2" '.locks += [{task: 1, commit: "c3", files: [{path: "a.sh", hash: "h4"}]}]'
restores "a file that the lock does not have is deleted" "a.sh c1 deleted,b.sh c1 h2" '.locks[0].files[0].hash = null'
restores "the whole issue takes every lock" "a.sh c1 h1,b.sh c1 h2,c.sh c2 h3" . all
restores "nothing when the task has no lock" "" . 3

# End to end: what receive.sh does with the reports of task 1, and what prompt.sh gives the agents.
# next.sh is tested in test-build-next.sh: here the test node starts as it starts it, and next.jq says what follows the review.
sample_repo; start_sample >/dev/null; bash "$scripts/build/brief.sh" 7; git branch feat/7-greeting
folder=$(record_dir 7)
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

tree=$(bash "$scripts/build/worktree.sh" 7 1 | tr -d '\r'); begin 1 test 1
has "starts with a prompt" "$(bash "$scripts/build/prompt.sh" 7 1 test)" "nodes/1-1-test.md"
[[ $tree == "$folder/task-1" && -d $tree ]] && ok "in its worktree" || bad "in its worktree" "$tree"
text=$(cat "$folder/nodes/1-1-test.md")
for part in "Issue 7, task 1, test, round 1" "briefs/1.md" "$tree" "nodes/test.md" "requirement-1" "None yet." ; do has "which has: $part" "$text" "$part"; done
has "and the report to fill in" "$(jq -c '[.task, .round, .node, (.checklist | map(.item))]' "$folder/nodes/1-1-test.json" | tr -d '\r')" '[1,1,"test",["requirement-1"'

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
has "with the test as it was" "$(cat "$tree/test-greet.sh")" '[[ $(bash greet.sh) == Hello ]]'
check "which passes" bash -c "cd '$tree' && bash test-greet.sh"; report 1 run-tests >/dev/null

# A review, started as next.sh starts it, that received finding 1. Finding 2 was found in the same round by another report.
fail='{result: "fail", problem: "It is rude.", breaks: "requirement-1", place: "greet.sh:1", harm: "x", since: null, send_to: "build", known: null}'
long='{result: "fail", problem: "Too long.", breaks: "file-test-greet.sh", place: "test-greet.sh:2", harm: "x", since: null, send_to: "build", known: null}'
change_record "[$fail, $long] as \$fails | .findings += [range(2) as \$n | \$fails[\$n] | {number: (\$n + 1), problem, evidence: \"seen\", breaks, place, harm,
  found: {task: 1, round: 1, run: 2}, since, introduced: \"unknown\", origin: \"unknown\", sent_to, attempts: 0, again: [], closings: [], status: \"\", status_run: null, status_evidence: null}]"
begin 1 review 1 '[1]'; bash "$scripts/build/prompt.sh" 7 1 review >/dev/null
has "a review can see the change" "$(cat "$folder/nodes/1-1-review.md")" "diff $(git rev-parse feat/7-greeting) $(git rev-parse feat/7-greeting-task-1)"
has "that the next agent receives" "$(cat "$folder/nodes/1-1-review.md")" "It is rude."
principle=$(jq -r '[.checklist[].item | select(startswith("principle-"))][0]' "$folder/nodes/1-1-review.json" | tr -d '\r')
touch "$tree/left.txt"; fill 1 1 review '.closed = [{finding: 1, status: "fixed", evidence: "read it"}]'
has "refuses a review that left a file" "$(receive 1 review)" 'not committed: ?? left.txt'; rm "$tree/left.txt"
fill 1 1 review '.closed = [{finding: 1, status: "fixed", evidence: "read it"}] | .result = "fail"
  | (.checklist[] | select(.item | IN("requirement-1", "file-greet.sh"))) += '"$fail"' + {problem: "It is still rude."}
  | (.checklist[] | select(.item | IN("file-test-greet.sh", "'"$principle"'"))) += '"$long"' + {place: "test-greet.sh:1"}'
bash "$scripts/build/tokens.sh" "Issue 7, task 1, review, round 1" 800
out=$(receive 1 review); has "asks whether it is the same problem" "$out" "Finding 2, in test-greet.sh:2: Too long."
has "and waits for the answer" "$out" "Then go on with: bash"
check "and closes the finding" record_has '.findings[0] | .status == "fixed" and .status_evidence == "read it"'
check "with one finding for the same problem in two items" record_has '.findings[2].problem == "It is still rude." and ([.runs[-1].checklist[] | select(.finding == 3)] | length) == 2'
check "keeps tokens that came before the report" record_has '.runs[-1].tokens == 800'
number=$(read_record 7 | jq '.runs[-1].number' | tr -d '\r')
bash "$scripts/build/record-fail.sh" 7 "$number" file-test-greet.sh 2 >/dev/null
check "records each fail that is the same" record_has '(.findings | length) == 3 and ([.runs[-1].checklist[] | select(.finding == 2)] | length) == 2'
said=$(read_record 7 | jq --arg task 1 --arg lost "" --arg now N --arg head "$(git rev-parse feat/7-greeting-task-1)" --argjson tests_running false --arg pending "" \
  --argjson verify false --arg verdict FAIL --argjson stopped null -f "$scripts/build/next.jq" 2>&1 | tr -d '\r')
says "wrong behavior that a review found goes back to test, with its finding" '.said | .do == "start" and .nodes[0].node == "test" and .nodes[0].findings == [3]' "$said"

# Verification has a copy only for it.
begin 1 verify 1; bash "$scripts/build/prompt.sh" 7 1 verify >/dev/null
copy=$folder/verify-1-1; [[ $(git -C "$copy" rev-parse HEAD) == $(git rev-parse feat/7-greeting-task-1) && -z $(git -C "$copy" status --porcelain) ]] && ok "a clean copy" || bad "a clean copy"
[[ $(cd "$folder/tools" && npm prefix | tr -d '\r' | tr '\\' /) == */build-7/tools ]] && ok "npm installs tools in their folder" || bad "npm installs tools in their folder"
finish
