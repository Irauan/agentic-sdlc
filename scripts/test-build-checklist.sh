#!/usr/bin/env bash
# Self-check for build/checklist.sh, build/checklist.jq and build/report.sh: run with `bash scripts/test-build-checklist.sh`.
# The lists are tested on checklist.jq with a record in memory; the changed files from Git, and report.sh, go through a repository.
source "$(dirname "$0")/test-build-start.sh"

# Unit tests of the lists: no repository. The record has the tasks of the sample issue.
record=$(jq -n '{locks: [], tasks: [
  {number: 1, name: "Print the greeting", result: "A command prints a greeting.",
   part_of: [{kind: "requirement", id: "2", name: "Greet by name", text: "The command greets the name it receives."}],
   checks: [{text: "the output is `Hello`.", citation: {kind: "requirement", id: "1", name: "Print a greeting", text: "The command prints a greeting."}}]},
  {number: 2, name: "Greet by name", result: "The command greets who it is told to.", part_of: [],
   checks: [{text: "the output has the name.", citation: {kind: "requirement", id: "2", name: "Greet by name", text: "The command greets the name it receives."}},
     {text: "the output is `Hello`.", citation: {kind: "scenario", id: "2.1", name: "Empty name", text: "it prints the plain greeting"}}]}]}')
items() { # items <task> <node> [jq change of the record] [changed files as JSON]
  printf '%s\n' "$(jq "${3:-.}" <<<"$record")" "${4:-[]}" | jq -s -f "$scripts/build/checklist.jq" --arg task "$1" --arg node "$2" \
    --rawfile principles "$scripts/../docs/engineering-principles.md" --rawfile done "$scripts/../docs/definition-of-done.md" | jq -rs '[.[].item] | join(" ")' | tr -d '\r'
}
lists() { # lists <name> <items> <arguments of items>
  local got; got=$(items "${@:3}" 2>&1); [[ $got == "$2" ]] && ok "$1" || bad "$1" "got: $got"
}
principles="principle-P2 principle-P3 principle-P4 principle-P5 principle-P6 principle-P7 principle-P8 principle-P9 principle-P10 principle-P11"
lock1='.locks = [{task: 1, checks: ["It is polite."]}]'

lists "test answers what the task completes" "requirement-1" 1 test
lists "build answers the locked tests" "locked-tests" 1 build
lists "review answers files, requirements, contributions and principles" "file-greet me.sh requirement-1 contribution-2 $principles tests-prove conventions" 1 review . '["greet me.sh"]'
lists "verify answers the manual checks of a task without scenarios" "manual-1.1" 1 verify "$lock1"
lists "a later lock has the manual checks" "manual-1.1 manual-1.2" 1 verify "$lock1"' | .locks += [{task: 1, checks: ["a", "b"]}]'
lists "a single task answers its checks over the whole issue" "requirement-1 check-1" all test '.tasks |= .[:1] | .tasks[0].checks += [{text: "It is short.", citation: null}]'
lists "the tests of the whole issue" "locked-tests done-1 done-4" all run-tests
lists "verification of the whole issue" "requirement-1 requirement-2 scenario-2.1 manual-1.1 done-2 done-3" all verify "$lock1"
lists "review of the whole issue" "file-greet me.sh requirement-1 requirement-2 scenario-2.1 $principles tests-prove conventions task-1 task-2 done-5 done-6 done-8" \
  all review . '["greet me.sh"]'

# End to end: checklist.sh reads the changed files from Git, and report.sh checks a report against its list.
sample_repo; start_sample >/dev/null
listed() { bash "$scripts/build/checklist.sh" 7 "$1" "$2" | jq -r '[.[].item] | join(" ")' | tr -d '\r'; }
saved=$(record_dir 7)/build.json
refuses() { # refuses <name> <problem> <task> <node> <jq change>: through report, and the record stays as it was
  local before out; before=$(<"$saved")
  if out=$(report "$3" "$4" "$5" 2>&1) || [[ $out != *"$2"* || $(<"$saved") != "$before" ]]; then bad "$1 (expected: $2)" "$out"; else ok "$1"; fi
}
rejects() { # rejects <name> <problem> <jq change of the good report of review>: the record stays as it was
  local before out; before=$(<"$saved"); jq "$3" "$tmp/good.json" > "$tmp/case.json"
  if out=$(bash "$scripts/build/report.sh" 7 1 review "$tmp/case.json" 2>&1) || [[ $out != *"$2"* || $(<"$saved") != "$before" ]]; then bad "$1 (expected: $2)" "$out"; else ok "$1"; fi
}
git branch feat/7-greeting
git switch -qc feat/7-greeting-task-1
commit_file "greet me.sh" Hello
got=$(listed 1 review)
[[ $got == "file-greet me.sh requirement-1 contribution-2 $principles tests-prove conventions" ]] && ok "checklist.sh lists the files a task changed" || bad "checklist.sh lists the files a task changed" "got: $got"

begin 1 test 1
refuses "first test without a lock" 'needs a lock' 1 test .
check "records a test" report 1 test '.lock = {}'
change_record '.locks += [{task: 1, checks: ["It is polite."], files: [], command: null}]'
check "has the run and no node running" record_has '.runs[0] as $r | $r.number == 1 and $r.task == 1 and $r.round == 1 and $r.tokens == 1000
  and ($r.commit | length) == 40 and $r.from == $r.commit and $r.checklist == [{item: "requirement-1", result: "pass", evidence: "seen"}] and .work["1"].active == []'
refuses "a node that is not running" 'is not running' 1 test .

begin 1 review 1
refuses "another round" 'round 2, not of review of task 1, round 1' 1 review '.round = 2'
# The report of that case, in round 1, answers every item: the other cases change it, and call report.sh alone.
jq '.round = 1' "$tmp/report.json" > "$tmp/good.json"
rejects "item not answered" 'The item principle-P2 was not answered' '.checklist |= map(select(.item != "principle-P2"))'
rejects "changed file not answered" 'The item file-greet me.sh was not answered' 'del(.checklist[0])'
rejects "item not on the list" 'The item speed is not on the list' '.checklist += [{item: "speed", result: "pass", evidence: "x"}]'
rejects "item answered twice" 'requirement-1 was answered more than once' '.checklist += [.checklist[1]]'
rejects "item without a result" 'The item requirement-1 has no result' 'del(.checklist[1].result)'
rejects "item without evidence" 'The item requirement-1 has no "evidence"' '.checklist[1].evidence = " "'
for key in problem breaks place harm; do
  rejects "fail without $key" "The item requirement-1 has no \"$key\"" ".result = \"fail\" | .checklist[1] += $fail_item | del(.checklist[1].$key)"
done
rejects "fail without its commit" 'does not say since which commit' ".result = \"fail\" | .checklist[1] += $fail_item | del(.checklist[1].since)"
rejects "fail sent to nobody" 'is not sent to test or build' ".result = \"fail\" | .checklist[1] += $fail_item | .checklist[1].send_to = \"verify\""
rejects "pass with a fail" 'The result is pass, and an item failed' ".checklist[1] += $fail_item"
rejects "fail without one" 'no item failed' '.result = "fail"'
rejects "no commit" 'has no commit' 'del(.commit)'
rejects "a commit that does not exist" 'does not exist' '.commit = "0000000000000000000000000000000000000000"'
rejects "an older commit" 'and the branch is at' ".commit = \"$(git rev-parse HEAD~1)\""
rejects "a finding that it did not receive" 'was not received' '.closed = [{finding: 3, status: "fixed", evidence: "x"}]'
rejects "a question without its parts" 'The question has no "recommendation"' '.result = "decision" | .question = {reason: "x", evidence: "y"}'
echo 'not json' > "$tmp/bad.json"
out=$(bash "$scripts/build/report.sh" 7 1 review "$tmp/bad.json" 2>&1) && bad "a report that is not JSON" || { [[ $out == *"not a JSON object"* ]] && ok "a report that is not JSON" || bad "a report that is not JSON" "$out"; }
before=$(listed 1 review)
jq ".result = \"fail\" | .checklist[1] += $fail_item" "$tmp/good.json" > "$tmp/case.json"
check "records a fail" bash "$scripts/build/report.sh" 7 1 review "$tmp/case.json"
[[ $(listed 1 review) == "$before" ]] && ok "the list is the same in the next round" || bad "the list is the same in the next round"

change_record '.findings = [{number: 1, sent_to: "build", attempts: 0, status: ""}, {number: 2, sent_to: "test", attempts: 0, status: ""}]'
begin 1 build 2 '[1, 2]'
refuses "build that closes a finding" 'cannot close' 1 build '.closed = [{finding: 1, status: "fixed", evidence: "x"}]'
begin 1 review 2 '[2]'
out=$(report 1 review . '.closed = []' 2>&1) && bad "a review that forgets a finding" || { [[ $out == *"whether finding 2 is still there"* ]] && ok "a review that forgets a finding" || bad "a review that forgets a finding" "$out"; }
check "stops for a decision with items left" report 1 build '.result = "decision" | .checklist = [] | .question = {reason: "a", evidence: "b", recommendation: "c"}'
check "has the question, and counts the attempt of the findings sent there" record_has '.questions == [.questions[0]] and .questions[0].kind == "decision" and .questions[0].answer == null
  and .work["1"].state == "asking" and (.findings | map(.attempts)) == [1, 0] and .runs[-1].received == [1, 2]'

git switch -q feat/7-greeting; git merge -q --no-ff -m "merge task 1" feat/7-greeting-task-1
got=$(listed all review)
[[ $got == "file-greet me.sh requirement-1 requirement-2 scenario-2.1 $principles tests-prove conventions task-1 task-2 done-5 done-6 done-8" ]] \
  && ok "checklist.sh compares the whole issue with the default branch" || bad "checklist.sh compares the whole issue with the default branch" "got: $got"
finish
