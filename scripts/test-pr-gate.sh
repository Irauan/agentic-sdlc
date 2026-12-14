#!/usr/bin/env bash
# Self-check for pr-gate.sh: run with `bash scripts/test-pr-gate.sh`.
source "$(dirname "$0")/test-build-start.sh"
source "$scripts/pr-gate.sh" # only defines opens_pr, the rule for which commands the gate checks
matches() { opens_pr "$2" && ok "matches: $1" || bad "matches: $1" "$2"; } # matches <name> <command>
misses() { opens_pr "$2" && bad "misses: $1" "$2" || ok "misses: $1"; }
matches "inside a longer command" "git push && gh pr create --fill"
matches "with the repository first" "gh pr -R a/b create --fill"
matches "its other name" "gh pr new"
matches "over two lines" $'gh pr \\\n  create --fill'
matches "over two lines in PowerShell" $'gh pr `\n  create --fill'
misses "another command" "gh pr view 3"
misses "a word that only starts the same" "gh pr created"
sample_repo
gate() { # gate <command> [session] [agent]
  jq -n --arg command "$1" --arg session "${2:-session-1}" --arg agent "${3:-}" --arg cwd "$PWD" '{session_id: $session, cwd: $cwd, tool_name: "Bash", tool_input: {command: $command}}
    + if $agent == "" then {} else {agent_id: $agent} end' | bash "$scripts/pr-gate.sh" 2>&1
}
allows() { local out; out=$(gate "${@:2}") && [[ -z $out ]] && ok "allows: $1" || bad "allows: $1" "$out"; } # allows <name> <arguments of gate...>
blocks() { # blocks <name> <arguments of gate...>
  local out code; out=$(gate "${@:2}"); code=$?
  [[ $code == 2 && $out == *"opens only after the whole issue passes"*FAIL* ]] && ok "blocks: $1" || bad "blocks: $1 (exit $code)" "$out"
}
pr='gh pr create --title x --body y'
allows "a session without a run" "$pr"
start_sample >/dev/null; git switch -qc feat/7-greeting
blocks "the main session" "$pr"
blocks "an agent" "$pr" session-1 a123
allows "another session" "$pr" session-2

# The whole issue passes: one task, as the pass over the whole issue.
change_record '.tasks |= .[:1] | .work |= {all}'
commit_file test-greet.sh true "test: greet"; commit_file greet.sh "echo Hello"
jq -n --arg commit "$(git rev-parse HEAD)" '{commit: $commit, command: "bash test-greet.sh", files: ["test-greet.sh"]}' > "$tmp/lock.json"; bash "$scripts/build/lock.sh" 7 all "$tmp/lock.json"
change_record '.work.all.round = 1'; report all run-tests '.started_at = "2026-12-10T22:00:00Z"' >/dev/null
begin all verify 1; report all verify >/dev/null; begin all review 1; report all review >/dev/null
allows "after the PASS" "$pr"
commit_file greet.sh "echo Bye"
blocks "a commit after the PASS" "$pr"
change_record '.ended = {at: "x", how: "stopped", finished: false}'
allows "a run that ended" "$pr"
jq -e 'any(.hooks.PreToolUse[].hooks[]; .command | contains("scripts/pr-gate.sh"))' "$scripts/../hooks/hooks.json" >/dev/null && ok "the plugin declares it" || bad "the plugin declares it"
finish
