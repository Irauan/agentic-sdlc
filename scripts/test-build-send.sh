#!/usr/bin/env bash
# Self-check for build/send.sh, build/state.sh, build/pull-request.sh and build/resume.sh, with a gh that keeps an issue in files:
# run with `bash scripts/test-build-send.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo
unset -f gh; export GH_FOLDER=$tmp/gh; mkdir -p "$GH_FOLDER/bin"
cat > "$GH_FOLDER/bin/gh" <<'G'
#!/usr/bin/env bash
# The commands that the scripts use. $GH_FOLDER/refuse has the start of a command that fails.
cd "$GH_FOLDER"; echo "$*" >> calls
if [[ -f refuse && "$*" == $(cat refuse)* ]]; then echo refused >&2; exit 1; fi
case "$1 $2 ${3:-}" in
  "issue view "*) grep -E "^(lane|backlog|build):" labels ;;
  "issue edit "*) shift 3; while [[ $# -gt 0 ]]; do case $1 in
      --add-label) echo "$2" >> labels ;; --remove-label) grep -vxF "$2" labels > labels.new; mv labels.new labels ;; esac; shift 2; done ;;
  "issue artifact list") cat documents ;;
  "issue artifact create") jq --arg name "$6" --rawfile body "$8" '. + [{number: (length + 1), name: $name, body: $body}]' documents > new && mv new documents ;;
  "issue artifact edit") jq --argjson number "$5" --rawfile body "$7" 'map(if .number == $number then .body = $body else . end)' documents > new && mv new documents ;;
  "pr list "*) if [[ -f pr ]]; then echo https://x/pull/1; fi ;;
  "pr create "*) while [[ $1 != --body-file ]]; do shift; done; cp "$2" pr; echo https://x/pull/1 ;;
  "pr edit "*) ;;
  *) echo "gh $* is not known here" >&2; exit 1 ;;
esac
G
chmod +x "$GH_FOLDER/bin/gh"; export PATH=$GH_FOLDER/bin:$PATH
printf 'lane:backlog\nbacklog:designed\narea:cli\n' > "$GH_FOLDER/labels"; echo '[{"number": 1, "name": "spec.md", "body": "x"}]' > "$GH_FOLDER/documents"
labels() { sort "$GH_FOLDER/labels" | tr -d '\r' | paste -sd ' '; }
is() { [[ $2 == "$3" ]] && ok "$1" || bad "$1 (expected: $3)" "$2"; }
refuses() { # refuses <name> <text> <command...>
  local out; if out=$("${@:3}" 2>&1) || [[ $out != *"$2"* ]]; then bad "$1 (expected: $2)" "$out"; else ok "$1"; fi
}
run() { bash "$scripts/build/$1.sh" 7 "${@:2}"; }
state() { change_record --arg t "$1" --argjson change "$2" '.work[$t] += $change'; }

git init -q --bare "$tmp/origin.git"; git remote add origin "$tmp/origin.git"; git push -q origin main; git remote set-head origin main
start_sample >/dev/null; git switch -qc feat/7-greeting; git push -q origin feat/7-greeting

echo "issue view" > "$GH_FOLDER/refuse"; refuses "without the network" 'could not be read' run state; rm "$GH_FOLDER/refuse"
check "tries again" run state
is "the start moves the issue to its lane, and keeps its other labels" "$(labels)" "area:cli lane:build"
: > "$GH_FOLDER/calls"; run state; is "uses GitHub only for a change" "$(cat "$GH_FOLDER/calls")" ""
state 1 '{"state": "joined"}'; run state; is "one task joined" "$(labels)" "area:cli lane:build"
state 2 '{"state": "joined"}'; run state; is "every task joined" "$(labels)" "area:cli build:implemented lane:build"
state all '{"state": "running", "step": "build", "round": 2}'; run state; is "the whole issue sent work back" "$(labels)" "area:cli lane:build"
state all '{"step": "check"}'; run state; is "and checks it again" "$(labels)" "area:cli build:implemented lane:build"
change_record '.work[] |= (.state = "waiting" | .step = null | .round = 0)'
refuses "documents of a run that goes on" 'did not end' run send
is "nothing is on the issue during the run" "$(jq length "$GH_FOLDER/documents" | tr -d '\r')" "1"

# A run that the user returns, and the next one.
refuses "a return without where to" 'Usage' run end returned
check "a return" run end returned backlog:refined
run state; is "leaves the lane" "$(labels)" "area:cli backlog:refined lane:backlog"
check "sends the documents" run send
is "one of each" "$(jq -r '[.[].name] | join(" ")' "$GH_FOLDER/documents" | tr -d '\r')" "spec.md tasks.md build.md"
jq -r '.[2].body' "$GH_FOLDER/documents" | grep -q 'Not finished. Ended with: returned' && ok "marked as not finished" || bad "marked as not finished"
start_sample >/dev/null; run end stopped 2>/dev/null; check "sends the ones of the next run" run send
is "updates the copies that are there" "$(jq length "$GH_FOLDER/documents" | tr -d '\r')" "3"
: > "$GH_FOLDER/calls"; run send; grep -qE 'create|edit' "$GH_FOLDER/calls" && bad "writes nothing the second time" "$(cat "$GH_FOLDER/calls")" || ok "writes nothing the second time"
echo "issue artifact edit" > "$GH_FOLDER/refuse"; jq '.[2].body = "old"' "$GH_FOLDER/documents" > "$GH_FOLDER/new"; mv "$GH_FOLDER/new" "$GH_FOLDER/documents"
refuses "a document that was not written" 'build.md on issue 7 is not the one of the run' run send; rm "$GH_FOLDER/refuse"

# Continue in another session.
rm -rf .worktrees/build-7; refuses "no run on this machine" 'no run on this machine' run resume
start_sample >/dev/null; git branch feat/7-greeting-task-1; begin 1 build 2
out=$(CLAUDE_CODE_SESSION_ID=session-2 bash "$scripts/build/resume.sh" 7)
check "ties the run to the session" record_has '.session == "session-2" and .work["1"].round == 2'
[[ $out == *'next.sh" 7 1 lost build'* ]] && ok "names the agents that were lost" || bad "names the agents that were lost" "$out"
change_record '.work["1"].active = [] | .work["1"].step = "run-tests"'
is "and the tasks that go on" "$(run resume | grep -c 'Go on with: .*next.sh" 7 1$')" "1"
run end stopped 2>/dev/null; refuses "a run that ended" 'ended' run resume

# The pull request.
rm -rf .worktrees/build-7; start_sample >/dev/null
echo "Greets people." > "$tmp/summary.md"
pr() { bash "$scripts/build/pull-request.sh" 7 "feat: greet people" "$tmp/summary.md"; }
refuses "a pull request without the PASS" 'did not pass' pr
change_record '.tasks |= .[:1] | .work |= {all}'
commit_file test-greet.sh true "test: greet"; commit_file greet.sh "echo Hello"
jq -n --arg commit "$(git rev-parse HEAD)" '{commit: $commit, command: "bash test-greet.sh", files: ["test-greet.sh"], corrections: [{what: "test-greet.sh:1", old: "Hi", new: "Hello"}]}' > "$tmp/lock.json"; run lock all "$tmp/lock.json"
begin all test 1; report all test '.lock = {} | .departures = [{what: "No colors", why: "None asked"}]' >/dev/null; begin all build 1; report all build >/dev/null
report all run-tests '.started_at = "2026-12-10T22:00:00Z"' >/dev/null
begin all verify 1; report all verify >/dev/null; begin all review 1; report all review >/dev/null
state all "$(jq -n --arg c "$(git rev-parse HEAD)" '{state: "passed", step: "join", passed: $c}')"
git switch -q main; commit_file greet.sh "echo Bye"; git push -q origin main; git switch -q feat/7-greeting
refuses "a branch that conflicts with the default one" 'conflicts with main in: greet.sh' pr
check "which goes back to build" record_has '.work.all | .state == "running" and .step == "conflict"'
[[ ! -f $GH_FOLDER/pr ]] && ok "and opens nothing" || bad "and opens nothing"
git push -qf origin "$(git merge-base main HEAD):main"; state all "$(jq -n --arg c "$(git rev-parse HEAD)" '{state: "passed", step: "join", passed: $c}')"
check "opens the pull request" pr
for text in "Greets people." "expected Hi, and now Hello" "No colors. Why: None asked" "Closes #7." "build.md"; do grep -qF "$text" "$GH_FOLDER/pr" && ok "which has: $text" || bad "which has: $text" "$(cat "$GH_FOLDER/pr")"; done
check "ends the run" record_has '.ended.finished and .pull_request == "https://x/pull/1"'
is "with the labels" "$(labels)" "area:cli build:reviewed lane:build"
is "and the documents" "$(jq -r '[.[].name] | join(" ")' "$GH_FOLDER/documents" | tr -d '\r')" "spec.md tasks.md build.md"
finish
