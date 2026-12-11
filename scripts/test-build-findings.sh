#!/usr/bin/env bash
# Self-check for build/findings.sh: run with `bash scripts/test-build-findings.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo; start_sample >/dev/null
base=$(git rev-parse HEAD)
git branch feat/7-greeting; git switch -qc feat/7-greeting-task-1
add() { # add <item> [number]: records the fail of the newest run
  read_record 7 | jq --arg item "$1" --argjson number "${2:-null}" '{run: .runs[-1].number, item: $item, number: $number}' > "$tmp/finding.json"
  bash "$scripts/build/findings.sh" add 7 "$tmp/finding.json"
}
close() { bash "$scripts/build/findings.sh" close 7 "$@"; }
gives() { # gives <name> <expected output> <command...>
  local out; out=$("${@:3}" 2>&1); [[ $out == "$2" ]] && ok "$1" || bad "$1 (expected: $2)" "$out"
}
refuses() { # refuses <name> <problem> <command...>
  local before out; before=$(read_record 7)
  if out=$("${@:3}" 2>&1) || [[ $out != *"$2"* || $(read_record 7) != "$before" ]]; then bad "$1 (expected: $2)" "$out"; else ok "$1"; fi
}
work() { begin "$@" >/dev/null && commit_file greet.sh "$RANDOM $*" && report "$1" "$2" '.lock = (if .node == "test" then {} else null end)' >/dev/null; } # one run of test or build, with a commit
failing() { # failing <task> <node> <round> <findings> <since commit or empty> [item] [jq change]: one run that fails
  begin "$1" "$2" "$3" "$4" && report "$1" "$2" '.result = "fail" | (.checklist[] | select(.item == "'"${6:-requirement-1}"'")) += '"$fail_item"' + {since: '"$([[ -n $5 ]] && echo "\"$5\"" || echo null)"'} | '"${7:-.}" >/dev/null
}

work 1 test 1; work 1 build 1; built=$(git rev-parse HEAD)           # runs 1 and 2
failing 1 review 1 '[]' "$built"                                     # run 3
gives "a new finding gets number 1" 1 add requirement-1
check "has every part, and the run that introduced it" record_has '.findings[0] == {number: 1, problem: "It is wrong.", evidence: "seen", breaks: "requirement-1",
  place: "greet.sh:1", harm: "No greeting.", found: {task: 1, round: 1, run: 3}, since: "'"$built"'", introduced: {task: 1, round: 1, run: 2}, origin: "new",
  sent_to: "build", attempts: 0, again: [], closings: [], status: "", status_run: null, status_evidence: null}'
check "the fail has the number of its finding" record_has '[.runs[-1].checklist[] | select(.result == "fail") | .finding] == [1]'
refuses "the same fail twice" 'already finding 1' add requirement-1
refuses "an item that did not fail" 'has no fail in "conventions"' add conventions
refuses "closing with the run that found it" 'found the problem or is older' close 1 fixed 3 "seen"

work 1 build 2 '[1]'; fixed=$(git rev-parse HEAD)                    # run 4
check "counts the attempt" record_has '.findings[0].attempts == 1'
refuses "the build closes its own fix" 'is of build, which cannot close' close 1 fixed 4 "done"
failing 1 review 2 '[1]' "$fixed" conventions                        # run 5
add conventions >/dev/null
check "one introduced by a fix" record_has '.findings[1] | .origin == "fix" and .introduced.run == 4'
check "a later review closes the first" close 1 fixed 5 "The output is right."
check "has who closed it and why" record_has '.findings[0] | .status == "fixed" and .status_run == 5 and .status_evidence == "The output is right."'
refuses "closing it twice" 'already fixed' close 1 fixed 5 "again"
refuses "closing without evidence" 'Usage' close 2 fixed 5 " "

work 1 build 3 '[2]'                                                 # run 6
failing 1 review 3 '[2]' "$built" tests-prove                        # run 7
add tests-prove >/dev/null
check "one found late" record_has '.findings[2] | .origin == "missed" and .introduced.run == 2 and .found.round == 3'
check "a later review withdraws another" close 2 withdrawn 7 "The convention allows it."

work 1 build 4 '[3]'                                                 # run 8
failing 1 review 4 '[3]' "" conventions                              # run 9
add conventions >/dev/null
check "one of unknown origin" record_has '.findings[3] | .origin == "unknown" and .introduced == "unknown"'
failing 1 review 4 '[3]' "$base" principle-P2                        # run 10
add principle-P2 >/dev/null
check "one older than the branch, found late" record_has '.findings[4] | .origin == "missed" and .introduced == "before"'

failing 1 review 5 '[3, 4, 5]' "$built"                              # run 11
gives "one that comes back keeps its number" 1 add requirement-1 1
check "is open again, and says in which run" record_has '(.findings | length) == 5 and (.findings[0] | .again == [11] and .closings == [5] and .status == "" and .status_run == null and .attempts == 1)'
failing 1 review 6 '[1, 3, 4, 5]' "$built" requirement-1 '(.checklist[] | select(.result == "fail")).known = 1'   # run 12
gives "one that the agent knows needs no number" 1 add requirement-1
check "still open, not counted as coming back" record_has '.findings[0].again == [11]'
refuses "closing one that the same run found" 'found the problem' close 1 fixed 12 "x"
failing 1 review 7 '[]' "" conventions
refuses "a number that does not exist" 'There is no finding 99' add conventions 99

# The whole issue, after a task missed the problem.
git switch -q feat/7-greeting; git merge -q --no-ff -m "merge task 1" feat/7-greeting-task-1
failing all review 1 '[]' "$built" conventions
add conventions >/dev/null
check "one that the task missed and the whole issue found" record_has '.findings[-1] | .origin == "missed" and .found.task == "all" and .introduced.task == 1'
change_record '.work.all.round = 1'
report all run-tests '.started_at = "2026-12-10T22:00:00Z" | .result = "fail" | (.checklist[0]) += '"$fail_item"' | .failures = [{test: "old", evidence: "x", before: true}, ('"$fail_item"' + {test: "greets"} | del(.result))]' >/dev/null
gives "a failure of the tests" 7 add failure-2
refuses "a test that failed before the story" 'already failed before the story' add failure-1
finish
