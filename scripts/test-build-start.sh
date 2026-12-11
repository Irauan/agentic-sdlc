#!/usr/bin/env bash
# Self-check for build/start.sh and build/record.sh: run with `bash scripts/test-build-start.sh`.
# The other tests of the build loop source this file for its temporary repository and its sample issue: sample_repo, start_sample.
set -uo pipefail
scripts=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$scripts/build/record.sh"
export CLAUDE_CODE_SESSION_ID=session-1
fails=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; echo "${2:-}"; fails=$((fails+1)); }
check() { # check <name> <command...>
  local out; if out=$("${@:2}" 2>&1); then ok "$1"; else bad "$1" "$out"; fi
}
finish() { if [[ $fails == 0 ]]; then echo "All passed."; else echo "$fails failed."; exit 1; fi; }
record_has() { read_record 7 | jq -e "$1"; } # record_has <jq condition about the record of issue 7>

# No test uses GitHub. The ones that need an answer from it bring their own gh.
gh() { :; }; export -f gh

sample_repo() { # Moves into a new repository with one commit, and sets $sample to the folder with the issue's documents.
  tmp=$(mktemp -d); trap 'cd /; rm -rf "$tmp"' EXIT
  sample=$tmp/issue
  mkdir -p "$sample" "$tmp/repo"; cd "$tmp/repo" || exit 1
  git init -q -b main; git config user.name Test; git config user.email test@example.com; git config core.autocrlf false; git config commit.gpgsign false
  echo start > app.txt; git add .; git commit -qm "chore: start"
  cat > "$sample/spec.md" <<'S'
## Requirements

1. **Print a greeting.** The command prints a greeting.
2. **Greet by name.** The command greets the name it receives.

## Acceptance scenarios

- **Empty name (2)**
  - **WHEN** the name is empty
  - **THEN** it prints the plain greeting
S
  cat > "$sample/design.md" <<'S'
## Design

One script prints the greeting.

- **Commands:**
  - **Tests:** `bash test-all.sh`
  - **Architecture:** none
  - **Start:** `bash greet.sh`

## Tasks

### 1. Print the greeting

A command prints a greeting.

- **Needs:** none
- **Files:** `greet.sh` (new), `test-greet.sh` (new, test)
- **Interface:**
  - `greet.sh` prints `Hello`.
- **Context:**
  - It has no dependencies.
- **Part of:**
  - Requirement 2, Greet by name
- **Check:**
  - **Requirement 1, Print a greeting:** the output is `Hello`.

### 2. Greet by name

The command greets who it is told to.

- **Needs:** 1
- **Files:** `greet.sh`, `test-name.sh` (new, test)
- **Interface:**
  - `greet.sh Ana` prints `Hello Ana`.
- **Context:**
  - The name is printed as it is.
- **Check:**
  - **Requirement 2, Greet by name:** the output has the name.
  - **Scenario 2.1, Empty name:** the output is `Hello`.
S
}
start_sample() { bash "$scripts/build/start.sh" 7 "$sample/spec.md" "$sample/design.md" feat/7-greeting "$@"; }
change_record() { save_record 7 "$(read_record 7 | jq "$@")"; } # change_record <jq arguments>
commit_file() { echo "$2" > "$1"; git add "$1"; git commit -qm "${3:-feat: change $1}"; } # commit_file <file> <text> [message]
begin() { # begin <task or all> <node> <round> [findings as JSON]: what next.sh does when it starts a node at the branch's last commit
  change_record --arg t "$1" --arg n "$2" --argjson r "$3" --argjson f "${4:-[]}" --arg from "$(task_head "$(read_record 7)" "$1")" '
    .work[$t] |= (.state = "running" | .round = $r | .active += [{node: $n, round: $r, agent: "Issue 7, task \($t), \($n), round \($r)", findings: $f, from: $from, started_at: "2026-12-10T22:00:00Z", lost: 0}])'
}
report() { # report <task or all> <node> [jq change] [last jq change]: records a report with every item passing, after the changes
  local round; round=$(read_record 7 | jq --arg t "$1" '.work[$t].round')
  bash "$scripts/build/checklist.sh" 7 "$1" "$2" | jq --arg t "$1" --arg n "$2" --argjson r "$round" --arg c "$(task_head "$(read_record 7)" "$1")" '
    {task: ($t | tonumber? // $t), round: $r, node: $n, result: (if $n | IN("test", "build") then "done" else "pass" end), commit: $c, tokens: 1000,
     checklist: map({item, result: "pass", evidence: "seen"}), closed: [], departures: [], extra_files: [], missing: [], question: null, lock: null}
    | '"${3:-.}" > "$tmp/report.json"
  # A verification or a review says that each finding it received, and does not name in a fail, is fixed.
  if [[ $2 == verify || $2 == review ]]; then
    local received; received=$(read_record 7 | jq -c --arg t "$1" --arg n "$2" '[.work[$t].active[] | select(.node == $n) | .findings[]]')
    jq --argjson received "$received" '.closed += [($received - [.checklist[].known?] - [.closed[].finding])[] | {finding: ., status: "fixed", evidence: "gone"}]' "$tmp/report.json" > "$tmp/full.json"
    mv "$tmp/full.json" "$tmp/report.json"
  fi
  if [[ -n ${4:-} ]]; then jq "$4" "$tmp/report.json" > "$tmp/full.json"; mv "$tmp/full.json" "$tmp/report.json"; fi
  bash "$scripts/build/report.sh" 7 "$1" "$2" "$tmp/report.json"
}
fail_item='{result: "fail", problem: "It is wrong.", evidence: "seen", breaks: "requirement-1", place: "greet.sh:1", harm: "No greeting.", since: null, send_to: "build", known: null}'

[[ ${BASH_SOURCE[0]} == "$0" ]] || return 0

refuses() { # refuses <name> <text of the reason> <command...>: exits 1 and leaves the repository's files as they were
  local before out code
  before=$(find . -type f ! -path './.git/objects/*' -exec sha256sum {} +)
  out=$("${@:3}" 2>&1); code=$?
  if [[ $code == 1 && $out == *"$2"* && $(find . -type f ! -path './.git/objects/*' -exec sha256sum {} +) == "$before" ]]; then ok "$1"
  else bad "$1 (exit $code, expected 1, \"$2\", and no change)" "$out"; fi
}

sample_repo
start="$scripts/build/start.sh"
echo "## Requirements" > "$tmp/empty.md"
refuses "a design that cannot be read" 'Requirement 2 is not in the specification' bash "$start" 7 "$tmp/empty.md" "$sample/design.md" feat/7-greeting
refuses "too many slots" 'from 1 to 3' start_sample 4
refuses "an issue that is not a number" 'not the number' bash "$start" ../7 "$sample/spec.md" "$sample/design.md" feat/7-greeting
refuses "no session" 'CLAUDE_CODE_SESSION_ID' env -u CLAUDE_CODE_SESSION_ID bash "$start" 7 "$sample/spec.md" "$sample/design.md" feat/7-greeting

git config commit.gpgsign true; git config gpg.format openpgp; git config gpg.program false
refuses "commits that cannot be signed" 'could not sign' start_sample
git config commit.gpgsign false
check "starts a run" start_sample
check "ties the run to the session, branch and commit" record_has '.issue == 7 and .session == "session-1" and .branch == "feat/7-greeting"
  and .base == "'"$(git rev-parse HEAD)"'" and .slots == 3 and .ended == null and .commands.tests == "bash test-all.sh"'
check "has every task waiting, and the whole issue" record_has '(.tasks | map(.number)) == [1, 2] and (.work | keys) == ["1", "2", "all"]
  and all(.work[]; .state == "waiting" and .round == 0) and .work["2"].branch == "feat/7-greeting-task-2"'
check "copies the documents" cmp "$sample/design.md" .worktrees/build-7/design.md
[[ -z $(git status --porcelain) ]] && ok "Git would commit nothing" || bad "Git would commit nothing" "$(git status --porcelain)"
refuses "a second run" 'already has a run' start_sample

# The example of docs/build.md and the real data have the same fields.
fields='[keys, (.work | map_values(keys) | .all)]'
example=$(awk '/^```json/ { p = 1; next } /^```/ { if (p) exit } p' "$scripts/../docs/build.md" | jq -c "$fields")
[[ $example == "$(read_record 7 | jq -c "$fields")" ]] && ok "matches docs/build.md" || bad "matches docs/build.md" "$example"

git worktree add -q -b other "$tmp/other"
[[ $(cd "$tmp/other" && read_record 7) == "$(read_record 7)" ]] && ok "reads it from a worktree" || bad "reads it from a worktree"
save_slots() { save_record 7 "$(read_record 7 | jq '.slots = 2')"; }
check "saves a change" save_slots
check "reads the change back" record_has '.slots == 2'
# Each is a process of its own, since they tell a dead holder by its process. Each round starts with the lock of a script that was killed.
add_one='set -euo pipefail; source "$0/build/record.sh"; hold_record 7; save_record 7 "$(read_record 7 | jq ".runs += [1]")"'
for round in 1 2 3 4 5; do
  mkdir "$(record_dir 7)/changing"; bash -c 'echo $$' > "$(record_dir 7)/changing/pid"
  for i in 1 2 3 4 5; do bash -c "$add_one" "$scripts" & done; wait
done
check "five scripts at once lose nothing" record_has '.runs | length == 25'
mkdir .worktrees/build-7/changing; echo 999999 > .worktrees/build-7/changing/pid
( hold_record 7 ) && ok "goes on after a script that was killed" || bad "goes on after a script that was killed"
[[ ! -e .worktrees/build-7/changing ]] && ok "lets go at the end" || bad "lets go at the end"
before=$(read_record 7)
for wrong in '' '{"issue": 7' '[]'; do
  if save_record 7 "$wrong" 2>/dev/null || [[ $(read_record 7) != "$before" || -e .worktrees/build-7/build.json.new ]]; then bad "keeps the old data instead of \"$wrong\""; else ok "keeps the old data instead of \"$wrong\""; fi
done

# A returned issue starts again on the branch it kept.
git branch feat/7-greeting; first=$(git rev-parse HEAD)
git commit -q --allow-empty -m "chore: move main"
save_record 7 "$(read_record 7 | jq '.ended = {at: "2026-12-10T23:00:00Z", how: "returned", finished: false}')"
check "starts again after the run ended" start_sample 1
check "starts from where the kept branch left main" record_has '.base == "'"$first"'" and .slots == 1 and .ended == null'
[[ $(ls .worktrees/build-7/build-*.json | wc -l) == 1 ]] && ok "keeps the data of the ended run" || bad "keeps the data of the ended run" "$(ls .worktrees/build-7)"

# An issue with a single task has only the pass over the whole issue.
sed '4,$d' "$sample/spec.md" > "$tmp/spec.md"
sed '/^### 2/,$d; /Part of/,/Requirement 2/d' "$sample/design.md" > "$tmp/design.md"
check "single task" bash "$start" 8 "$tmp/spec.md" "$tmp/design.md" feat/8-greeting
[[ $(read_record 8 | jq -c '.work | keys') == '["all"]' ]] && ok "single task has only the whole issue" || bad "single task has only the whole issue"
finish
