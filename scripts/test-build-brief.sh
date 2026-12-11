#!/usr/bin/env bash
# Self-check for build/brief.sh and build/tasks.sh: run with `bash scripts/test-build-brief.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo; start_sample >/dev/null
folder=.worktrees/build-7
tasks() { bash "$scripts/build/tasks.sh" 7; }
shows() { # shows <name> <jq change of the record> <text of the two lines>
  change_record "$2"
  local out; out=$(tasks 2>&1)
  [[ -z $out && $(sed '1,2d' $folder/tasks.md) == "$3" ]] && ok "$1" || bad "$1" "$out$(cat $folder/tasks.md)"
}
has() { grep -qF -- "$2" "$folder/briefs/$1.md" && ok "brief $1 has: $2" || bad "brief $1 has: $2" "$(cat "$folder/briefs/$1.md")"; }
lacks() { grep -qF -- "$2" "$folder/briefs/$1.md" && bad "brief $1 lacks: $2" "$(cat "$folder/briefs/$1.md")" || ok "brief $1 lacks: $2"; }

echo old > "$tmp/old"; mkdir -p $folder/briefs; cp "$tmp/old" $folder/briefs/9.md
check "writes the briefs" bash "$scripts/build/brief.sh" 7
[[ $(ls $folder/briefs | tr '\n' ' ') == "1.md 2.md " ]] && ok "one per task, and none of an earlier run" || bad "one per task, and none of an earlier run" "$(ls $folder/briefs)"
has 1 "# Task 1. Print the greeting"
has 1 "A command prints a greeting."
has 1 '- **Files:** `greet.sh` (new), `test-greet.sh` (new, test)'
has 1 '- `greet.sh` prints `Hello`.'
has 1 "- It has no dependencies."
has 1 "The command prints a greeting."
has 1 '**How to check it:** the output is `Hello`.'
has 1 "### Requirement 2, Greet by name"
has 1 "The command greets the name it receives."
has 1 '- **Full test suite:** `bash test-all.sh`'
lacks 1 "Empty name"
lacks 1 "greet.sh Ana"
has 2 "- **Needs:** 1, already in the branch"
has 2 "### Scenario 2.1, Empty name"
has 2 "- **THEN** it prints the plain greeting"
lacks 2 "What it only contributes to"
lacks 2 "It has no dependencies."

first='- [ ] 1. Print the greeting' second='- [ ] 2. Greet by name'
shows "nothing started" . "$first"$'\n'"$second"
[[ $(head -1 $folder/tasks.md) == "# Tasks of issue 7" ]] && ok "has the title" || bad "has the title"
for step in test:testing build:building "run-tests:running tests" "check:verifying and reviewing"; do
  shows "${step#*:}" ".work[\"1\"] += {state: \"running\", step: \"${step%%:*}\"}" "$first (${step#*:})"$'\n'"$second"
done
shows "waiting for the user" '.work["1"].state = "asking"' "$first (waiting for the user)"$'\n'"$second"
shows "passed and not joined is not marked" '.work["1"].state = "passed"' "$first (joining)"$'\n'"$second"
shows "joined is marked" '.work["1"].state = "joined"' "- [x] 1. Print the greeting"$'\n'"$second"

right=$(cat $folder/tasks.md)
by_hand() { # by_hand <name> <command that changes tasks.md>
  eval "$2"; local out; out=$(tasks)
  [[ $out == *"changed by hand"* && $(cat $folder/tasks.md) == "$right" && -z $(tasks) ]] && ok "by hand: $1" || bad "by hand: $1" "$out"
}
by_hand "rewritten" "sed -i 's/Greet by name/Greet/' $folder/tasks.md"
by_hand "added" "echo '- [ ] 3. Another' >> $folder/tasks.md"
by_hand "removed" "sed -i '\$d' $folder/tasks.md"
by_hand "marked" "sed -i 's/\\[ \\]/[x]/' $folder/tasks.md"
by_hand "deleted" "rm $folder/tasks.md"

# An issue with a single task follows the whole issue.
change_record '.tasks |= .[:1] | .work = {all: (.work.all + {state: "running", step: "build"})}'; tasks
[[ $(tail -1 $folder/tasks.md) == "$first (building)" ]] && ok "single task in progress" || bad "single task in progress" "$(cat $folder/tasks.md)"
change_record '.work.all.state = "passed"'; tasks
[[ $(tail -1 $folder/tasks.md) == "- [x] 1. Print the greeting" ]] && ok "single task passed" || bad "single task passed" "$(cat $folder/tasks.md)"
finish
