#!/usr/bin/env bash
# Self-check for build/send.sh, build/state.sh, build/pull-request.sh and build/resume.sh, with a gh that keeps an issue in files:
# run with `bash scripts/test-build-send.sh`. The labels (build/labels.jq) and the documents to write (build/send.jq) are tested
# in memory; the rest is GitHub and git, so it goes through the scripts in a repository.
source "$(dirname "$0")/test-build-start.sh"
is() { [[ $2 == "$3" ]] && ok "$1" || bad "$1 (expected: $3)" "$2"; }

# Unit tests of the labels: no repository, one jq per case.
idle='{state: "waiting", step: null}'
labels_of() { jq -nr "{tasks: [1, 2], ended: null, work: {\"1\": $idle, \"2\": $idle, all: $idle}} | $1" | jq -r -f "$scripts/build/labels.jq" | tr -d '\r'; }
joined='.work["1"].state = "joined" | .work["2"].state = "joined"'
is "the start moves the issue to its lane" "$(labels_of .)" "lane:build"
is "one task joined" "$(labels_of '.work["1"].state = "joined"')" "lane:build"
is "every task joined" "$(labels_of "$joined")" "lane:build,build:implemented"
is "the whole issue sent work back" "$(labels_of "$joined"' | .work.all += {state: "running", step: "build"}')" "lane:build"
is "or has a conflict" "$(labels_of "$joined"' | .work.all += {state: "running", step: "conflict"}')" "lane:build"
is "and checks it again" "$(labels_of "$joined"' | .work.all += {state: "running", step: "check"}')" "lane:build,build:implemented"
is "a single task is never implemented alone" "$(labels_of '.tasks = [1] | .work["1"].state = "joined"')" "lane:build"
is "leaves the lane when returned" "$(labels_of '.ended = {how: "returned", to: "backlog:refined"}')" "lane:backlog,backlog:refined"
is "the whole issue passed" "$(labels_of '.work.all.state = "passed"')" "lane:build,build:reviewed"

# Unit tests of the documents that send.sh writes.
writes() { # writes <documents of the issue as JSON>: what send.jq says to do with tasks.md ("T") and build.md ("B")
  jq -nr -f "$scripts/build/send.jq" --arg tasks $'T\n' --arg build B <<<"$1" | tr -d '\r' | tr '\t' ' ' | paste -sd ,
}
is "one of each, the first time" "$(writes '[{"number": 1, "name": "spec.md", "body": "x"}]')" "tasks.md ,build.md "
is "writes nothing the second time" "$(writes '[{"number": 2, "name": "tasks.md", "body": "T\r\n\n"}, {"number": 3, "name": "build.md", "body": "B"}]')" ""
is "updates the copies that are there" "$(writes '[{"number": 2, "name": "tasks.md", "body": "T"}, {"number": 3, "name": "build.md", "body": "old"}]')" "build.md 3"
is "no answer from GitHub is no documents" "$(writes '')" "tasks.md ,build.md "
is "two documents with one name" "$(writes '[{"number": 2, "name": "tasks.md", "body": "T"}, {"number": 3, "name": "tasks.md", "body": "T"}]')" "tasks.md many,build.md "

# End to end, with GitHub in files.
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
printf 'lane:backlog\nbuild:planned\narea:cli\n' > "$GH_FOLDER/labels"; echo '[{"number": 1, "name": "spec.md", "body": "x"}]' > "$GH_FOLDER/documents"
labels() { sort "$GH_FOLDER/labels" | tr -d '\r' | paste -sd ' '; }
documents() { jq -r '[.[].name] | join(" ")' "$GH_FOLDER/documents" | tr -d '\r'; }
refuses() { # refuses <name> <text> <command...>
  local out; if out=$("${@:3}" 2>&1) || [[ $out != *"$2"* ]]; then bad "$1 (expected: $2)" "$out"; else ok "$1"; fi
}
run() { bash "$scripts/build/$1.sh" 7 "${@:2}"; }
echo "Greets people." > "$tmp/summary.md"
pr() { bash "$scripts/build/pull-request.sh" 7 "feat: greet people" "$tmp/summary.md"; }

git init -q --bare "$tmp/origin.git"; git remote add origin "$tmp/origin.git"; git push -q origin main; git remote set-head origin main
start_sample >/dev/null
# Before its branch exists, so that the verdict fails at once.
refuses "a pull request without the PASS" 'did not pass' pr
git switch -qc feat/7-greeting; git push -q origin feat/7-greeting

echo "issue view" > "$GH_FOLDER/refuse"; refuses "without the network" 'could not be read' run state; rm "$GH_FOLDER/refuse"
check "tries again" run state
is "the start moves the issue to its lane, and keeps its other labels" "$(labels)" "area:cli lane:build"
: > "$GH_FOLDER/calls"; run state; is "uses GitHub only for a change" "$(cat "$GH_FOLDER/calls")" ""
refuses "documents of a run that goes on" 'did not end' run send
is "nothing is on the issue during the run" "$(jq length "$GH_FOLDER/documents" | tr -d '\r')" "1"

# A run that the user returns.
refuses "a return without where to" 'Usage' run end returned
check "a return" run end returned backlog:refined
run state; is "leaves the lane" "$(labels)" "area:cli backlog:refined lane:backlog"
# GitHub refuses tasks.md, and takes build.md. The pull request sends them again.
echo "issue artifact create 7 --name tasks.md" > "$GH_FOLDER/refuse"; refuses "a document that was not written" 'tasks.md on issue 7 is not the one of the run' run send; rm "$GH_FOLDER/refuse"
jq -r '.[] | select(.name == "build.md") | .body' "$GH_FOLDER/documents" | grep -q 'Not finished. Ended with: returned' && ok "sends the documents, marked as not finished" || bad "sends the documents, marked as not finished"

# Continue in another session.
refuses "a run that ended" 'ended' run resume
refuses "no run on this machine" 'no run on this machine' bash "$scripts/build/resume.sh" 8
change_record '.ended = null | .work["2"] += {state: "running", step: "run-tests", round: 1}
  | .work["1"] += {state: "running", round: 2, active: [{node: "build", round: 2, agent: "Issue 7, task 1, build, round 2", findings: [], from: "x", started_at: "2026-12-10T22:00:00Z", lost: 0}]}'
out=$(CLAUDE_CODE_SESSION_ID=session-2 bash "$scripts/build/resume.sh" 7)
check "ties the run to the session" record_has '.session == "session-2" and .work["1"].round == 2'
[[ $out == *'next.sh" 7 1 lost build'* ]] && ok "names the agents that were lost" || bad "names the agents that were lost" "$out"
is "and the tasks that go on" "$(grep -c 'Go on with: .*next.sh" 7 2$' <<<"$out")" "1"

# The pull request, of a record that passes, written at once instead of by the nodes.
commit_file test-greet.sh true "test: greet"; commit_file greet.sh "echo Hello"; head=$(git rev-parse HEAD)
jq -n --arg commit "$head" '{commit: $commit, command: "bash test-greet.sh", files: ["test-greet.sh"], corrections: [{what: "test-greet.sh:1", old: "Hi", new: "Hello"}]}' > "$tmp/lock.json"
change_record '.session = "session-1" | .tasks |= .[:1] | .work |= {all: (.all + {state: "running", active: []})}'
run lock all "$tmp/lock.json" || bad "lock"
items=$(for node in run-tests verify review; do run checklist all $node; done | jq -sc '[.[] | map(.item)]')
change_record --arg c "$head" --argjson items "$items" '.runs = [["test", "build", "run-tests", "verify", "review"] | to_entries[] | {number: (.key + 1), task: "all",
  round: 1, node: .value, result: (if .key < 2 then "done" else "pass" end), from: $c, commit: $c, started_at: "2026-12-10T22:00:00Z", ended_at: "2026-12-10T22:01:00Z",
  tokens: 1, received: [], has_lock: (.key == 0), checklist: [($items[.key - 2] // [])[] | {item: ., result: "pass", evidence: "seen"}], departures: [], extra_files: [],
  missing: [], closed: [], failures: []}] | .runs[0].departures = [{what: "No colors", why: "None asked"}] | .work.all += {state: "passed", step: "join", passed: $c}'
git switch -q main; commit_file greet.sh "echo Bye"; git push -q origin main; git switch -q feat/7-greeting
refuses "a branch that conflicts with the default one" 'conflicts with main in: greet.sh' pr
check "which goes back to build" record_has '.work.all | .state == "running" and .step == "conflict"'
[[ ! -f $GH_FOLDER/pr ]] && ok "and opens nothing" || bad "and opens nothing"
git push -qf origin "$(git merge-base main HEAD):main"; change_record --arg c "$head" '.work.all += {state: "passed", step: "join", passed: $c}'
check "opens the pull request" pr
for text in "Greets people." "expected Hi, and now Hello" "No colors. Why: None asked" "Closes #7." "build.md"; do grep -qF "$text" "$GH_FOLDER/pr" && ok "which has: $text" || bad "which has: $text" "$(cat "$GH_FOLDER/pr")"; done
check "ends the run" record_has '.ended.finished and .pull_request == "https://x/pull/1"'
is "with the labels" "$(labels)" "area:cli build:reviewed lane:build"
is "one of each, created or updated" "$(documents)" "spec.md build.md tasks.md"
[[ $(jq -r '.[] | select(.name == "build.md") | .body' "$GH_FOLDER/documents") == *"https://x/pull/1"* ]] && ok "and updates the copy of build.md" || bad "and updates the copy of build.md"
finish
