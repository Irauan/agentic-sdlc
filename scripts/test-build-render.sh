#!/usr/bin/env bash
# Self-check for build/render.sh: run with `bash scripts/test-build-render.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo; start_sample >/dev/null
file=.worktrees/build-7/build.md
has() { grep -qF -- "$2" $file && ok "$1" || bad "$1 (expected: $2)" "$(cat $file)"; }
write() { bash "$scripts/build/render.sh" 7 || bad "writes build.md"; }

write
[[ $(grep '^## ' $file) == "$(awk '/^```markdown/ { p = 1; next } /^```/ { p = 0 } p && /^## /' "$scripts/../docs/build.md")" ]] && ok "has the sections of docs/build.md, in order" \
  || bad "has the sections of docs/build.md, in order" "$(grep '^## ' $file)"
[[ $(grep -c '^None\.$' $file) == 9 ]] && ok "an empty section says so" || bad "an empty section says so" "$(cat $file)"
has "in progress" "In progress."
has "the architecture was not checked" "The architecture was not checked"

# Three rounds of task 1, and one of the whole issue, with each kind of finding.
change_record '
  def run($n; $task; $round; $node): {number: $n, task: $task, round: $round, node: $node, result: "done", from: .base, commit: .base, started_at: "s", ended_at: "e", tokens: null,
    received: [], checklist: [{item: "done-2", result: "pass", evidence: "Used it.\nTwice."}], departures: [], extra_files: [], missing: [], closed: [], failures: []};
  def finding($n; $task; $round; $by; $origin): {number: $n, problem: "Problem \($n)", evidence: "seen", breaks: "requirement-1", place: "greet.sh:\($n)", harm: "Bad.",
    found: {task: $task, round: $round, run: 4}, since: null, introduced: $by, origin: $origin, sent_to: "build", attempts: 2, again: [], status: "", status_run: null, status_evidence: null};
  {task: 1, round: 1, run: 2} as $first | {task: 1, round: 2, run: 5} as $fix
  | .runs = [run(1; 1; 1; "test"), run(2; 1; 1; "build"), run(3; 1; 1; "run-tests"), run(4; 1; 1; "review"), run(5; 1; 2; "build"), run(6; 1; 2; "review"), run(7; 1; 3; "build"), run(8; 1; 3; "review"), run(9; "all"; 1; "verify")]
  | .findings = [finding(1; 1; 1; $first; "new"), finding(2; 1; 1; $first; "new"), finding(3; 1; 2; $fix; "fix"), finding(4; 1; 2; $first; "missed"),
      finding(5; 1; 3; "unknown"; "unknown"), finding(6; 1; 3; "before"; "missed"), finding(7; "all"; 1; $first; "missed")]
  | .findings[0] += {status: "fixed", status_run: 6, status_evidence: "Right now."}
  | .findings[1].again = [8]
  | .runs[1] += {tokens: 500, departures: [{what: "No cache.", why: "Not needed."}], extra_files: ["extra.txt"], missing: [{what: "The folder.", where: "README"}]}
  | .runs[2].failures = [{test: "old test", before: true}]
  | .locks = [{task: 1, commit: .base, command: "bash t.sh", files: [{path: "t.sh", hash: "abc"}], checks: ["Polite."], checks_hash: "def", reason: "It was wrong.", supported_by: "requirement-1", corrections: [{what: "t.sh:1", old: "10", new: "8"}]}]
  | .questions = [{number: 1, task: 1, kind: "decision", reason: "Why?", evidence: "e", recommendation: "r", at: "x", answer: null}]'
write
has "round 1" "| 1 | 1 | test, build, run-tests, review | 2 | 0 | 0 | 0 | 2 |"
has "round 2" "| 1 | 2 | build, review | 2 | 1 | 1 | 0 | 0 |"
has "round 3" "| 1 | 3 | build, review | 2 | 0 | 1 | 1 | 0 |"
has "the whole issue" "| all | 1 | verify | 1 | 0 | 1 | 0 | 0 |"
has "the share found in the first round" "- **Task 1:** 2 of the 5 problems that existed in round 1 were found in it."
has "the share of the whole issue" "- **Whole issue:** 1 of the 1 problems that existed in round 1 were found in it."
has "a closed finding" "- **Status:** fixed, by run 6: Right now."
has "where a finding came from" "- **Introduced in:** Task 1, round 2, run 5"
has "a finding that came back" "2 attempts, came back in run 8"
has "the definition of done, in one line" "2. The verification succeeded. **pass:** Used it. Twice."
has "open findings in the definition of done" "**fail:** open findings: 2, 3, 4, 5, 6, 7."
has "an item not checked" "**Not checked yet.**"
has "a locked hash" '  - `t.sh`: abc'
has "a corrected test" "  - t.sh:1: expected 10, now 8"
has "a departure" "- **Task 1, run 2:** No cache. Why: Not needed."
has "what a brief did not say" "- **Task 1, run 2:** The folder. Found in: README"
has "a file that the brief did not name" 'changed `extra.txt`'
has "an old failure" "- old test"
has "a question" "  - Answer: none yet"
has "the tokens of a run" "- **Tokens:** 500"
change_record '.ended = {at: "x", how: "stopped", finished: false}'; write
has "a run that did not finish" "Not finished. Ended with: stopped."
finish
