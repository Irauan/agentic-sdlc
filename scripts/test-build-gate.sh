#!/usr/bin/env bash
# Self-check for build-gate.sh: run with `bash scripts/test-build-gate.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo
gate() { # gate <session> <descriptions of the running agents as JSON, or null>
  jq -n --arg session "$1" --arg cwd "$PWD" --argjson agents "${2:-[]}" '{session_id: $session, cwd: $cwd, hook_event_name: "Stop", stop_hook_active: false}
    + if $agents == null then {} else {background_tasks: [$agents[] | {id: "a", type: "subagent", status: "running", description: .}]} end' | bash "$scripts/build-gate.sh" 2>&1
}
ends() { # ends <name> [session] [agents]: the turn ends, and the record does not change
  local before out; before=$(read_record 7 2>/dev/null); out=$(gate "${2:-session-1}" "${3:-[]}")
  [[ -z $out && $(read_record 7 2>/dev/null) == "$before" ]] && ok "$1" || bad "$1" "$out"
}
goes_on() { # goes_on <name> <text of the reason> [agents]
  local out; out=$(gate session-1 "${3:-[]}")
  if jq -e --arg text "$2" '.decision == "block" and (.reason | contains($text))' >/dev/null 2>&1 <<<"$out"; then ok "$1"; else bad "$1 (expected: $2)" "$out"; fi
}
state() { change_record --arg t "$1" --argjson change "$2" '.work[$t] += $change'; } # state <task> <fields as JSON>

ends "no run, such as before the approval"
start_sample >/dev/null; change_record --arg here "$PWD" '.work[].worktree = $here'; git branch feat/7-greeting; git switch -qc feat/7-greeting-task-1
goes_on "tasks that can start" "<task>: 1"
ends "another session" session-2
[[ -z $(jq -n '{session_id: "session-1", cwd: "/"}' | CLAUDE_PROJECT_DIR=/ bash "$scripts/build-gate.sh" 2>&1) ]] && ok "outside a repository" || bad "outside a repository"
mkdir deep; out=$(jq -n --arg cwd "$PWD/deep" '{session_id: "session-1", cwd: $cwd, background_tasks: []}' | bash "$scripts/build-gate.sh"); rmdir deep
[[ $out == *'"block"'* ]] && ok "from another folder of the repository" || bad "from another folder of the repository" "$out"

bash "$scripts/build/next.sh" 7 1 >/dev/null 2>&1
agent='["Issue 7, task 1, test, round 1"]'
ends "an agent still running" session-1 "$agent"
echo $$ > .worktrees/build-7/tests-1.pid; ends "tests still running"; rm .worktrees/build-7/tests-1.pid
goes_on "an agent that is not in the list is lost" 'next.sh" 7 1 lost test' '["Another agent"]'
ends "a version of Claude Code that lists no agents" session-1 null
commit_file test-greet.sh true "test: greet"; report 1 test '.lock = {}' >/dev/null
goes_on "an incomplete record" "its tests were not locked"
jq -n --arg commit "$(git rev-parse HEAD)" '{commit: $commit, command: "bash test-greet.sh", files: ["test-greet.sh"]}' > "$tmp/lock.json"; bash "$scripts/build/lock.sh" 7 1 "$tmp/lock.json"
goes_on "a node that ended" 'Task 1 goes on with'
begin 1 build 1; commit_file greet.sh "echo Hello"; report 1 build >/dev/null; state 1 '{"step": "run-tests"}'
bash "$scripts/build/run-tests.sh" 7 1; state 1 '{"step": "check"}'
goes_on "a verdict that is FAIL" "The node review did not run."
begin 1 review 1; report 1 review >/dev/null
goes_on "a verdict that is PASS" "the verdict is PASS"
bash "$scripts/build/next.sh" 7 1 >/dev/null 2>&1
goes_on "a task that passed" 'join.sh" 7 1'
state 1 '{"state": "joined"}'
goes_on "what can start after a task joined" "<task>: 2"
good=$(read_record 7)
state 2 '{"state": "asking", "step": "test", "round": 1}'; change_record '.questions = [{number: 1, task: 2, kind: "decision", reason: "Which?", evidence: "x", recommendation: "y", at: "z", answer: null}]'
ends "only the user's answer is missing"
change_record '.questions[0].answer = "This."'
goes_on "the user answered" "<task>: 2"
save_record 7 "$good"; change_record '.tasks |= .[:1] | .work |= {"1": .["1"], all}'; change_record '.tasks += [.tasks[0] + {number: 3}] | .work["3"] = .work["1"]'
goes_on "every task joined" 'next.sh" 7 all'
save_record 7 "$good"; rm -f .worktrees/build-7/gate.txt
for i in 1 2 3 4 5; do out=$(gate session-1); done; last=$(gate session-1)
[[ $out == *'"block"'* && $last == *systemMessage* && $last != *'"block"'* ]] && ok "the same reason five times, and then the user sees it" || bad "the same reason five times, and then the user sees it" "$out$last"
change_record '.ended = {at: "x", how: "stopped", finished: false}'
ends "a run that ended"
jq -e '.hooks.Stop[0].hooks[0].command | contains("scripts/build-gate.sh")' "$scripts/../hooks/hooks.json" >/dev/null && ok "the plugin declares it" || bad "the plugin declares it"
finish
