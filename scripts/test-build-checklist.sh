#!/usr/bin/env bash
# Self-check for build/checklist.sh and build/report.sh: run with `bash scripts/test-build-checklist.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo; start_sample >/dev/null
items() { bash "$scripts/build/checklist.sh" 7 "$1" "$2" | jq -r '[.[].item] | join(" ")' | tr -d '\r'; }
lists() { # lists <name> <task> <node> <items>
  local got; got=$(items "$2" "$3" 2>&1); [[ $got == "$4" ]] && ok "$1" || bad "$1" "got: $got"
}
refuses() { # refuses <name> <problem> <task> <node> <jq change>: the record stays as it was
  local before out; before=$(read_record 7)
  if out=$(report "$3" "$4" "$5" 2>&1) || [[ $out != *"$2"* || $(read_record 7) != "$before" ]]; then bad "$1 (expected: $2)" "$out"; else ok "$1"; fi
}
git branch feat/7-greeting
git switch -qc feat/7-greeting-task-1
principles="principle-P2 principle-P3 principle-P4 principle-P5 principle-P6 principle-P7 principle-P8 principle-P9 principle-P10 principle-P11"

lists "test answers what the task completes" 1 test "requirement-1"
lists "build answers the locked tests" 1 build "locked-tests"
commit_file "greet me.sh" Hello
lists "review answers files, requirements, contributions and principles" 1 review \
  "file-greet me.sh requirement-1 contribution-2 $principles tests-prove conventions"

begin 1 test 1
refuses "first test without a lock" 'needs a lock' 1 test .
check "records a test" report 1 test '.lock = {}'
change_record '.locks += [{task: 1, checks: ["It is polite."], files: [], command: null}]'
lists "verify answers the manual checks of a task without scenarios" 1 verify "manual-1.1"
check "has the run and no node running" record_has '.runs[0] as $r | $r.number == 1 and $r.task == 1 and $r.round == 1 and $r.tokens == 1000
  and ($r.commit | length) == 40 and $r.from == $r.commit and $r.checklist == [{item: "requirement-1", result: "pass", evidence: "seen"}] and .work["1"].active == []'
refuses "a node that is not running" 'is not running' 1 test .

begin 1 review 1
refuses "item not answered" 'The item principle-P2 was not answered' 1 review '.checklist |= map(select(.item != "principle-P2"))'
refuses "changed file not answered" 'The item file-greet me.sh was not answered' 1 review 'del(.checklist[0])'
refuses "item not on the list" 'The item speed is not on the list' 1 review '.checklist += [{item: "speed", result: "pass", evidence: "x"}]'
refuses "item answered twice" 'requirement-1 was answered more than once' 1 review '.checklist += [.checklist[1]]'
refuses "item without a result" 'The item requirement-1 has no result' 1 review 'del(.checklist[1].result)'
refuses "item without evidence" 'The item requirement-1 has no "evidence"' 1 review '.checklist[1].evidence = " "'
for key in problem breaks place harm; do
  refuses "fail without $key" "The item requirement-1 has no \"$key\"" 1 review ".result = \"fail\" | .checklist[1] += $fail_item | del(.checklist[1].$key)"
done
refuses "fail without its commit" 'does not say since which commit' 1 review ".result = \"fail\" | .checklist[1] += $fail_item | del(.checklist[1].since)"
refuses "fail sent to nobody" 'is not sent to test or build' 1 review ".result = \"fail\" | .checklist[1] += $fail_item | .checklist[1].send_to = \"verify\""
refuses "pass with a fail" 'The result is pass, and an item failed' 1 review ".checklist[1] += $fail_item"
refuses "fail without one" 'no item failed' 1 review '.result = "fail"'
refuses "no commit" 'has no commit' 1 review 'del(.commit)'
refuses "a commit that does not exist" 'does not exist' 1 review '.commit = "0000000000000000000000000000000000000000"'
refuses "an older commit" 'and the branch is at' 1 review ".commit = \"$(git rev-parse HEAD~1)\""
refuses "another round" 'round 2, not of review of task 1, round 1' 1 review '.round = 2'
refuses "a finding that it did not receive" 'was not received' 1 review '.closed = [{finding: 3, status: "fixed", evidence: "x"}]'
refuses "a question without its parts" 'The question has no "recommendation"' 1 review '.result = "decision" | .question = {reason: "x", evidence: "y"}'
echo 'not json' > "$tmp/bad.json"
out=$(bash "$scripts/build/report.sh" 7 1 review "$tmp/bad.json" 2>&1) && bad "a report that is not JSON" || { [[ $out == *"not a JSON object"* ]] && ok "a report that is not JSON" || bad "a report that is not JSON" "$out"; }
before=$(items 1 review)
check "records a fail" report 1 review ".result = \"fail\" | .checklist[1] += $fail_item"
[[ $(items 1 review) == "$before" ]] && ok "the list is the same in the next round" || bad "the list is the same in the next round"

change_record '.findings = [{number: 1, sent_to: "build", attempts: 0, status: ""}, {number: 2, sent_to: "test", attempts: 0, status: ""}]'
begin 1 build 2 '[1, 2]'
refuses "build that closes a finding" 'cannot close' 1 build '.closed = [{finding: 1, status: "fixed", evidence: "x"}]'
begin 1 review 2 '[2]'
out=$(report 1 review . '.closed = []' 2>&1) && bad "a review that forgets a finding" || { [[ $out == *"whether finding 2 is still there"* ]] && ok "a review that forgets a finding" || bad "a review that forgets a finding" "$out"; }
check "stops for a decision with items left" report 1 build '.result = "decision" | .checklist = [] | .question = {reason: "a", evidence: "b", recommendation: "c"}'
check "has the question, and counts the attempt of the findings sent there" record_has '.questions == [.questions[0]] and .questions[0].kind == "decision" and .questions[0].answer == null
  and .work["1"].state == "asking" and (.findings | map(.attempts)) == [1, 0] and .runs[-1].received == [1, 2]'

git switch -q feat/7-greeting; git merge -q --no-ff -m "merge task 1" feat/7-greeting-task-1
lists "the tests of the whole issue" all run-tests "locked-tests done-1 done-4"
lists "verification of the whole issue" all verify "requirement-1 requirement-2 scenario-2.1 manual-1.1 done-2 done-3"
lists "review of the whole issue" all review \
  "file-greet me.sh requirement-1 requirement-2 scenario-2.1 $principles tests-prove conventions task-1 task-2 done-5 done-6 done-8"
finish
