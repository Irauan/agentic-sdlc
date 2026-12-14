#!/usr/bin/env bash
# Self-check for build/findings.sh and its rules in build/findings-fail.jq, findings-add.jq and findings-close.jq:
# run with `bash scripts/test-build-findings.sh`. The rules are tested with records in memory; a few cases go through findings.sh in a repository.
source "$(dirname "$0")/test-build-start.sh"

# Unit tests of the rules: no repository. The commits b0 (the base), c1, c2 and c4 follow each other.
record=$(jq -nc "$fail_item"' as $fail
  | def run($n; $task; $round; $node; $from; $commit; $fails):
      {number: $n, task: $task, round: $round, node: $node, from: $from, commit: $commit, received: [], checklist: [$fails[] | $fail + .], failures: []};
  {issue: 7, base: "b0", findings: [], runs: [
    run(1; 1; 1; "test"; "b0"; "c1"; []), run(2; 1; 1; "build"; "c1"; "c2"; []),
    run(3; 1; 1; "review"; "c2"; "c2"; [{item: "requirement-1", since: "c2"}]),
    run(4; 1; 2; "build"; "c2"; "c4"; []) + {received: [1]},
    run(5; 1; 2; "review"; "c4"; "c4"; [{item: "conventions", since: "c4"}, {item: "principle-P2", since: "b0"}, {item: "tests-prove", since: null}]),
    run(6; 1; 3; "review"; "c4"; "c4"; [{item: "tests-prove", since: "c2"}]),
    run(7; "all"; 1; "review"; "c4"; "c4"; [{item: "conventions", since: "c2"}]),
    run(8; "all"; 1; "run-tests"; "c4"; "c4"; []) + {failures: [{test: "old", evidence: "x", before: true}, ($fail + {test: "greets"} | del(.result))]}]}')
# A finding of run 3, as findings.sh adds it.
one='{number: 1, found: {task: 1, round: 1, run: 3}, again: [], closings: [], status: "", status_run: null, status_evidence: null}'
adds() { # adds <run> <item> [jq change of the finding file] [jq change of the record]: what findings-add.jq gives for the fail
  local inputs fail having
  inputs=$(jq -c --argjson run "$1" --arg item "$2" "${4:-.}"' | ., ({run: $run, item: $item} | '"${3:-.}"')' <<<"$record")
  fail=$(jq -sc -f "$scripts/build/findings-fail.jq" <<<"$inputs")
  [[ -n $fail ]] || { echo "no fail"; return; }
  # The commits that descend from the one where the problem started, as findings.sh asks git.
  case $(jq -r '.since // ""' <<<"$fail" | tr -d '\r') in b0) having='["b0","c1","c2","c4"]' ;; c2) having='["c2","c4"]' ;; c4) having='["c4"]' ;; *) having='[]' ;; esac
  printf '%s\n' "$inputs" "$fail" "$having" | jq -sc -f "$scripts/build/findings-add.jq"
}
closes() { # closes <number> <fixed or withdrawn> <run> [jq change of the record]: what findings-close.jq gives
  jq -c "${4:-.}" <<<"$record" | jq -c --argjson number "$1" --arg status "$2" --argjson by "$3" --arg evidence "Seen." -f "$scripts/build/findings-close.jq"
}
is() { # is <name> <jq condition about the output> <output>
  jq -e "$2" >/dev/null 2>&1 <<<"$3" && ok "$1" || bad "$1 (expected: $2)" "$3"
}
refused() { is "$1" '.problem | contains("'"$2"'")' "$3"; } # refused <name> <problem> <output>

out=$(adds 3 requirement-1)
is "a new finding gets number 1" '.print == 1' "$out"
is "has every part, and the run that introduced it" '.record.findings[0] == {number: 1, problem: "It is wrong.", evidence: "seen", breaks: "requirement-1",
  place: "greet.sh:1", harm: "No greeting.", found: {task: 1, round: 1, run: 3}, since: "c2", introduced: {task: 1, round: 1, run: 2}, origin: "new",
  sent_to: "build", attempts: 0, again: [], closings: [], status: "", status_run: null, status_evidence: null}' "$out"
is "the fail has the number of its finding" '[.record.runs[2].checklist[] | select(.result == "fail") | .finding] == [1]' "$out"
refused "the same fail twice" 'already finding 1' "$(adds 3 requirement-1 . '.runs[2].checklist[0].finding = 1')"
is "an item that did not fail" '. == "no fail"' "\"$(adds 3 conventions)\""
is "one introduced by a fix" '.record.findings[0] | .origin == "fix" and .introduced.run == 4' "$(adds 5 conventions)"
is "one found late" '.record.findings[0] | .origin == "missed" and .introduced.run == 2 and .found.round == 3' "$(adds 6 tests-prove)"
is "one of unknown origin" '.record.findings[0] | .origin == "unknown" and .introduced == "unknown"' "$(adds 5 tests-prove)"
is "one older than the branch, found late" '.record.findings[0] | .origin == "missed" and .introduced == "before"' "$(adds 5 principle-P2)"
out=$(adds 6 tests-prove '.number = 1' ".findings = [$one + {status: \"fixed\", status_run: 5, status_evidence: \"x\", closings: [5]}]")
is "one that comes back keeps its number" '.print == 1' "$out"
is "is open again, and says in which run" '(.record.findings | length) == 1 and (.record.findings[0] | .again == [6] and .closings == [5] and .status == "" and .status_run == null)' "$out"
out=$(adds 6 tests-prove . ".findings = [$one] | .runs[5].checklist[0].known = 1")
is "one that the agent knows needs no number" '.print == 1' "$out"
is "still open, not counted as coming back" '.record.findings[0].again == []' "$out"
refused "a number that does not exist" 'There is no finding 99' "$(adds 6 tests-prove '.number = 99')"
is "one that the task missed and the whole issue found" '.record.findings[0] | .origin == "missed" and .found.task == "all" and .introduced.task == 1' "$(adds 7 conventions)"
is "a failure of the tests" '.print == 1 and .record.runs[7].failures[1].finding == 1' "$(adds 8 failure-2)"
refused "a test that failed before the story" 'already failed before the story' "$(adds 8 failure-1)"

closed=".findings = [$one]"
refused "closing with the run that found it" 'found the problem or is older' "$(closes 1 fixed 3 "$closed")"
refused "the build closes its own fix" 'is of build, which cannot close' "$(closes 1 fixed 4 "$closed")"
out=$(closes 1 fixed 5 "$closed")
is "a later review closes the first" 'has("record")' "$out"
is "has who closed it and why" '.record.findings[0] | .status == "fixed" and .status_run == 5 and .status_evidence == "Seen." and .closings == [5]' "$out"
refused "closing it twice" 'already fixed' "$(closes 1 fixed 6 "$closed | .findings[0].status = \"fixed\"")"
is "a later review withdraws another" '.record.findings[0].status == "withdrawn"' "$(closes 1 withdrawn 5 "$closed")"
refused "closing one that the same run found" 'found the problem' "$(closes 1 fixed 6 "$closed | .runs[5].checklist[0].finding = 1")"

# End to end: findings.sh with a record of real commits, which it asks git about.
sample_repo; mkdir -p .worktrees/build-7; base=$(git rev-parse HEAD)
commit_file test-greet.sh true "test: greet"; tested=$(git rev-parse HEAD); commit_file greet.sh "echo Hello"; built=$(git rev-parse HEAD)
save_record 7 "$(jq --arg base "$base" --arg tested "$tested" --arg built "$built" '.base = $base
  | .runs |= (.[:4] | map(.from |= ({b0: $base, c1: $tested, c2: $built}[.] // $built) | .commit |= ({c1: $tested}[.] // $built)) | .[2].checklist[0].since = $built | .[3].node = "review")' <<<"$record")"
add() { echo "{\"run\": 3, \"item\": \"$1\"}" > "$tmp/finding.json"; bash "$scripts/build/findings.sh" add 7 "$tmp/finding.json"; }
close() { bash "$scripts/build/findings.sh" close 7 "$@"; }
refuses() { # refuses <name> <problem> <command...>: exits 1 and leaves the record as it was
  local before out; before=$(read_record 7)
  if out=$("${@:3}" 2>&1) || [[ $out != *"$2"* || $(read_record 7) != "$before" ]]; then bad "$1 (expected: $2)" "$out"; else ok "$1"; fi
}
refuses "findings.sh: an item that did not fail" 'Run 3 has no fail in "conventions"' add conventions
out=$(add requirement-1 2>&1); [[ $out == 1 ]] && ok "findings.sh numbers a fail" || bad "findings.sh numbers a fail" "$out"
check "findings.sh: the commit of its run introduced it" record_has '.findings[0] | .introduced.run == 2 and .origin == "new" and .since == "'"$built"'"'
refuses "findings.sh: the same fail twice" 'already finding 1' add requirement-1
refuses "findings.sh: closing without evidence" 'Usage' close 1 fixed 4 " "
check "findings.sh: a later review closes it" close 1 fixed 4 "The output is right."
check "findings.sh: saves who closed it" record_has '.findings[0] | .status == "fixed" and .status_run == 4'
finish
