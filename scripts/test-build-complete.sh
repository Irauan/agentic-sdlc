#!/usr/bin/env bash
# Self-check for build/complete.sh: run with `bash scripts/test-build-complete.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo; start_sample >/dev/null
file=.worktrees/build-7/build.md
render() { bash "$scripts/build/render.sh" 7; }
complete() { bash "$scripts/build/complete.sh" 7; }
is_complete() { local out; out=$(complete 2>&1) && [[ -z $out ]] && ok "$1" || bad "$1" "$out"; }
lacks() { # lacks <name> <text>
  local out; if out=$(complete 2>&1) || [[ $out != *"$2"* ]]; then bad "$1 (expected: $2)" "$out"; else ok "$1"; fi
}
without() { # without <name> <jq change of the record> <text>: reported, and complete again once it is undone
  change_record "$2"; lacks "$1" "$3"; save_record 7 "$good"
}
lock() { # lock <task> <file> [jq change]
  jq -n --arg commit "$(git rev-parse HEAD)" --arg file "$2" '{commit: $commit, command: "bash \($file)", files: [$file]} | '"${3:-.}" > "$tmp/lock.json"
  bash "$scripts/build/lock.sh" 7 "$1" "$tmp/lock.json"
}
tests() { change_record --arg t "$1" --argjson r "$2" '.work[$t].round = $r | .work[$t].step = "run-tests"'; report "$1" run-tests '.started_at = "2026-12-10T22:00:00Z"' >/dev/null || bad "$1 run-tests"; }

lacks "no build.md" "build.md does not exist."
render; is_complete "a run that just started"

# Task 1 in two rounds: the review finds a problem, its test is corrected, and the next round passes.
git branch feat/7-greeting; git switch -qc feat/7-greeting-task-1
commit_file test-greet.sh true $'test: greet\n\nCheck: It is polite.'
begin 1 test 1; change_record '.work["1"].step = "test"'; report 1 test '.lock = {}' >/dev/null; render
lacks "a test run whose lock was not recorded" "Run 1: its tests were not locked."
lock 1 test-greet.sh; render; is_complete "a task after its tests"
begin 1 build 1; commit_file greet.sh "echo Hello"
report 1 build '.departures = [{what: "No cache.", why: "Not needed."}] | .missing = [{what: "The folder.", where: "README"}] | .extra_files = ["x.txt"]' >/dev/null
tests 1 1
begin 1 verify 1; report 1 verify >/dev/null; begin 1 review 1; change_record '.work["1"].step = "check"'
report 1 review '.result = "fail" | (.checklist[] | select(.item == "conventions")) += '"$fail_item"' + {since: .commit}' >/dev/null; render
lacks "a fail without its finding" "the fail in conventions has no finding."
echo '{"run": 5, "item": "conventions"}' > "$tmp/finding.json"; bash "$scripts/build/findings.sh" add 7 "$tmp/finding.json" >/dev/null
render; is_complete "a task after its first round"
commit_file test-greet.sh "true again" $'test: greet\n\nCheck: It is polite.'
begin 1 test 2; report 1 test '.lock = {}' >/dev/null
lock 1 test-greet.sh '. + {reason: "It expected 10.", supported_by: "requirement-1", corrections: [{what: "line 1", old: "10", new: "8"}]}'
begin 1 build 2 '[1]'; commit_file greet.sh "echo Hello."; report 1 build >/dev/null; tests 1 2
begin 1 verify 2; report 1 verify >/dev/null; begin 1 review 2 '[1]'; report 1 review >/dev/null; render
lacks "a closed finding that was not applied" "finding 1 was not closed, and the report says that it is fixed."
bash "$scripts/build/findings.sh" close 7 1 fixed 10 "It reads well."
change_record '.work["1"] += {state: "joined", step: "join"}'; render
is_complete "a task that joined"

for text in "Departures" "No cache. Why: Not needed." "The folder. Found in: README" "x.txt" "expected 10, now 8" "It expected 10. Supported by requirement-1" "fixed, by run 10: It reads well." \
  "Manual check: It is polite." "feat/7-greeting" "Run 10: Task 1, round 2, review" "**Tokens:** 1000" "\`principle-P2\`: pass. seen"; do
  grep -qF -- "$text" $file && ok "build.md has: $text" || bad "build.md has: $text" "$(cat $file)"
done

good=$(read_record 7); text=$(cat $file)
while IFS= read -r section; do
  grep -vxF -- "$section" <<<"$text" > $file; lacks "without the section ${section#\#\# }" "build.md has no section \"${section#\#\# }\"."
done < <(grep '^## ' <<<"$text")
grep -v '^### Run 2:' <<<"$text" > $file; lacks "without a run in build.md" "build.md does not have run 2."
grep -v '^### Finding 1:' <<<"$text" > $file; lacks "without a finding in build.md" "build.md does not have finding 1."
printf '%s\n' "$text" > $file
for key in branch base locks runs findings questions; do without "without $key" "del(.$key)" "\"$key\""; done
for key in task round node result commit checklist tokens; do without "a run without its $key" "del(.runs[1].$key)" "has no \"$key\"."; done
without "a run with an empty commit" '.runs[1].commit = null' 'Run 2 has no "commit".'
without "an item without a result" '.runs[3].checklist[0].result = null' 'Run 4, item manual-1.1, has no "result".'
without "an item without evidence" '.runs[3].checklist[0].evidence = ""' 'Run 4, item manual-1.1, has no "evidence".'
without "a departure without its reason" 'del(.runs[1].departures[0].why)' 'a departure, has no "why".'
without "what was missing without where it was" 'del(.runs[1].missing[0].where)' 'has no "where".'
for key in problem evidence breaks found introduced origin sent_to status; do without "a finding without its $key" "del(.findings[0].$key)" "Finding 1 has no \"$key\"."; done
without "a closed finding without evidence" '.findings[0].status_evidence = null' 'Finding 1 has no "status_evidence".'
without "a lock without the hash of its file" 'del(.locks[0].files)' 'has no "files".'
without "a second lock without its reason" '.locks[1].reason = null' 'has no "reason".'
without "a correction without the old expectation" 'del(.locks[1].corrections[0].old)' 'has no "old".'
without "a task that joined without a review" 'del(.runs[] | select(.node == "review")) | del(.findings[])' "Task 1 has no run of review."
without "a pass without the definition of done" '.work.all.state = "passed"' "The definition of done has no evidence for item 1."

change_record '.ended = {at: "2026-12-10T23:00:00Z", how: "stopped", finished: false}'; render
is_complete "a run that ended early, with task 2 not started"
grep -qx "Not finished. Ended with: stopped." $file && ok "says that it did not finish" || bad "says that it did not finish" "$(head -3 $file)"
finish
