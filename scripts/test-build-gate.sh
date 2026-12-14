#!/usr/bin/env bash
# Self-check for build-gate.sh and build-gate.jq: run with `bash scripts/test-build-gate.sh`.
# What each task waits for is tested on build-gate.jq with records in memory; a few cases go through build-gate.sh in a repository.
source "$(dirname "$0")/test-build-start.sh"

# Unit tests of what each task waits for: no repository, one jq per case.
idle='{state: "waiting", step: null, active: []}'
run="{tasks: [{number: 1}, {number: 2}], questions: [], work: {\"1\": $idle, \"2\": $idle, all: $idle}}"
waits() { # waits <jq change of the record> [descriptions of the running agents as JSON, or null]: the lines of build-gate.jq, joined
  jq -n "$run | $1" | jq -r --argjson hook "$(jq -n --argjson agents "${2:-[]}" '{session_id: "session-1"}
    + if $agents == null then {} else {background_tasks: [$agents[] | {id: "a", type: "subagent", status: "running", description: .}]} end')" \
    -f "$scripts/build-gate.jq" | tr -d '\r' | tr '\t' ' ' | paste -sd ,
}
is() { [[ $2 == "$3" ]] && ok "$1" || bad "$1 (expected: $3)" "$2"; }
agent='.work["1"] += {state: "running", step: "test", active: [{node: "test", agent: "Issue 7, task 1, test, round 1"}]}'

is "an agent still running" "$(waits "$agent" '["Issue 7, task 1, test, round 1"]')" ""
is "an agent that is not in the list is lost" "$(waits "$agent" '["Another agent"]')" "lost 1 test"
is "a version of Claude Code that lists no agents" "$(waits "$agent" null)" ""
is "a node that ended" "$(waits '.work["1"] += {state: "running", step: "test"}')" "next 1 "
is "a task that was checked" "$(waits '.work["1"] += {state: "running", step: "check"}')" "check 1 "
is "a task that passed" "$(waits '.work["1"].state = "passed"')" "join 1 "
is "a task that waits for the user is left to the slots" "$(waits '.work["2"].state = "asking" | .questions = [{task: 2, answer: "This."}]')" ""
is "only the user's answer is missing" "$(waits '.work.all.state = "asking" | .questions = [{task: "all", answer: null}]')" ""
is "the user answered" "$(waits '.work.all.state = "asking" | .questions = [{task: "all", answer: "This."}]')" "next all "
is "a task that did not join" "$(waits '.work["1"].state = "joined"')" ""
is "every task joined" "$(waits '.work["1"].state = "joined" | .work["2"].state = "joined"')" "next all "
is "a single task" "$(waits '.tasks |= .[:1] | .work |= {all}')" "next all "
is "the whole issue passed" "$(waits '.work.all.state = "passed"')" "finish all "

# End to end: build-gate.sh reads the record, and adds what slots.sh, complete.sh and verdict.sh say.
sample_repo
gate() { # gate <session> <descriptions of the running agents as JSON> [folder]
  jq -n --arg session "$1" --arg cwd "${3:-$PWD}" --argjson agents "${2:-[]}" '{session_id: $session, cwd: $cwd, hook_event_name: "Stop", stop_hook_active: false,
    background_tasks: [$agents[] | {id: "a", type: "subagent", status: "running", description: .}]}' | bash "$scripts/build-gate.sh" 2>&1
}
ends() { # ends <name> [session]: the turn ends, and the record does not change
  local before out; before=$(read_record 7 2>/dev/null); out=$(gate "${2:-session-1}")
  [[ -z $out && $(read_record 7 2>/dev/null) == "$before" ]] && ok "$1" || bad "$1" "$out"
}
says() { # says <name> <output> <text...>: the gate blocks the turn with all the texts
  local text; for text in "${@:3}"; do jq -e --arg text "$text" '.decision == "block" and (.reason | contains($text))' >/dev/null 2>&1 <<<"$2" || { bad "$1 (expected: $text)" "$2"; return; }; done; ok "$1"
}

ends "no run, such as before the approval"
start_sample >/dev/null; git branch feat/7-greeting; git switch -qc feat/7-greeting-task-1
ends "another session" session-2
[[ -z $(jq -n '{session_id: "session-1", cwd: "/"}' | CLAUDE_PROJECT_DIR=/ bash "$scripts/build-gate.sh" 2>&1) ]] && ok "outside a repository" || bad "outside a repository"
# The same reason four times already, so the fifth still blocks and the sixth goes to the user.
printf '4\nThese tasks can start now, each with: bash "%s/build/next.sh" 7 <task>: 1\n' "$scripts" > .worktrees/build-7/gate.txt
mkdir deep; out=$(gate session-1 '[]' "$PWD/deep"); rmdir deep
says "tasks that can start, from another folder of the repository" "$out" "<task>: 1"
out=$(gate session-1)
[[ $out == *systemMessage* && $out != *'"block"'* && ! -f .worktrees/build-7/gate.txt ]] && ok "the same reason five times, and then the user sees it" || bad "the same reason five times, and then the user sees it" "$out"

# One call for every kind of line, with copies of task 1 as tasks 3 to 5. Task 2 has no branch, so its verdict is quick.
change_record '.tasks += [range(3; 6) as $n | .tasks[0] + {number: $n}]
  | .work["1"] += {state: "joined", active: [{node: "test", round: 1, agent: "Issue 7, task 1, test, round 1", findings: [], from: "x", started_at: "2026-12-10T22:00:00Z", lost: 0}]}
  | .work["2"] += {state: "running", step: "check", round: 1} | .work["3"] = .work["2"] + {state: "passed"} | .work["4"] = .work["2"] + {step: "build"}
  | .work["5"] = .work["3"] | .work.all.state = "passed"
  | .runs = [{number: 1, task: 1, round: 1, node: "test", result: "done", from: .base, commit: .base, started_at: "2026-12-10T22:00:00Z",
    ended_at: "2026-12-10T22:01:00Z", tokens: 1, received: [], checklist: [], departures: [], extra_files: [], missing: [], closed: [], has_lock: true, failures: []}]'
echo $$ > .worktrees/build-7/tests-5.pid; out=$(gate session-1 '["Another agent"]'); rm .worktrees/build-7/tests-5.pid
says "every kind of line, an incomplete record, and the verdict" "$out" 'next.sh" 7 1 lost test' "Task 2 was checked, and the verdict is FAIL" \
  'Task 3 passed. Join it with: bash "'"$scripts"'/build/join.sh" 7 3' 'Task 4 goes on with: bash "'"$scripts"'/build/next.sh" 7 4' "The whole issue passed." \
  "The record is not complete" "its tests were not locked"
jq -e '.reason | contains("join.sh\" 7 5") | not' >/dev/null <<<"$out" && ok "tests still running" || bad "tests still running" "$out"

change_record '.ended = {at: "x", how: "stopped", finished: false}'
ends "a run that ended"
jq -e '.hooks.Stop[0].hooks[0].command | contains("scripts/build-gate.sh")' "$scripts/../hooks/hooks.json" >/dev/null && ok "the plugin declares it" || bad "the plugin declares it"
finish
