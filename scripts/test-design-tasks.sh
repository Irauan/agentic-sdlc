#!/usr/bin/env bash
# Self-check for design-tasks.sh: run with `bash scripts/test-design-tasks.sh`.
set -uo pipefail
cd "$(dirname "$0")" || exit 1
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fails=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; echo "$2"; fails=$((fails+1)); }
run() { printf '%s\n' "$1" > "$tmp/spec.md"; printf '%s\n' "$2" > "$tmp/design.md"; bash design-tasks.sh "$tmp/spec.md" "$tmp/design.md" 2>&1; }
gives() { # gives <name> <spec> <design> <jq condition>
  if out=$(run "$2" "$3") && jq -e "$4" >/dev/null 2>&1 <<<"$out"; then ok "$1"; else bad "$1" "$out"; fi
}
refuses() { # refuses <name> <design> <text of the problem>
  out=$(run "$spec" "$2"); code=$?
  if [[ $code == 1 && $out == *"$3"* ]]; then ok "$1"; else bad "$1 (exit $code, expected 1 and: $3)" "$out"; fi
}

spec='## Requirements

1. **Read labels.** It reads every label.
2. **Keep names: all of them.** It keeps each name.

## Acceptance scenarios

- **Empty list (1)**
  - **WHEN** there is no label
  - **THEN** it prints nothing
- **Odd name (2)**
  - **WHEN** a name has a "quote"
  - **THEN** it stays
- **Long list (1)**
  - **WHEN** there are 100 labels
  - **THEN** it prints 100'
design='## Design

Read them.

- **Commands:**
  - **Tests:** `make test`
  - **Architecture:** none
  - **Start:** `make run`, then open it.

## Tasks

### 1. Read the list

It reads
the list.

- **Needs:** none
- **Files:** `a.sh`, `b.sh` (new), `test-a.sh` (test), `test-b.sh` (new, test)
- **Interface:**
  - `a.sh` prints "labels".
- **Context:**
  - Names may have a \ in them.
- **Part of:**
  - Requirement 2, Keep names: all of them
- **Check:**
  - The list is read.

### 2. Print the list

It prints the list.

- **Needs:** 1
- **Files:** none
- **Large:** it is a rename.
- **Interface:**
  - It prints.
- **Context:**
  - One per line.
- **Check:**
  - **Requirement 1, Read labels:** count them.
  - **Requirement 2, Keep names: all of them:** compare them.
  - **Scenario 1.2, Long list:** use 100.'

gives "reads every part of a task" "$spec" "$design" '
  .tasks | length == 2 and (.[0] | .number == 1 and .name == "Read the list" and .result == "It reads\nthe list." and .needs == [] and .large == null
    and .interface == ["`a.sh` prints \"labels\"."] and .context == ["Names may have a \\ in them."]
    and (.part_of | map(.id)) == ["2"] and .checks == [{text: "The list is read.", citation: null}])
  and (.[1] | .needs == [1] and .files == [] and .large == "it is a rename." and .part_of == [])'
gives "reads the commands" "$spec" "$design" '.commands == {tests: "make test", architecture: null, start: "`make run`, then open it."}'
gives "tells new files and tests apart" "$spec" "$design" '
  .tasks[0].files == [{path: "a.sh", new: false, test: false}, {path: "b.sh", new: true, test: false},
    {path: "test-a.sh", new: false, test: true}, {path: "test-b.sh", new: true, test: true}]'
gives "adds the text each citation has in the specification" "$spec" "$design" '
  .tasks[1].checks[0] == {text: "count them.", citation: {kind: "requirement", id: "1", name: "Read labels", text: "It reads every label."}}
  and .tasks[1].checks[1].citation.name == "Keep names: all of them"'
gives "numbers scenarios by their position in the requirement" "$spec" "$design" '
  .tasks[1].checks[2].citation == {kind: "scenario", id: "1.2", name: "Long list", text: "- **WHEN** there are 100 labels\n- **THEN** it prints 100"}'
unix=$(run "$spec" "$design")
if out=$(run "${spec//$'\n'/$'\r\n'}" "${design//$'\n'/$'\r\n'}") && [[ $out == "$unix" ]]; then ok "Windows line endings"; else bad "Windows line endings" "$out"; fi
example=$(awk '/^```markdown/ { n++; next } /^```/ { if (n == 2) exit; next } n == 2' ../docs/design.md)
gives "the example of docs/design.md follows the format" '## Requirements

1. **Ignore spaces around commas.** Spaces do not matter.

## Acceptance scenarios

- **Space after the comma (1)**
  - **WHEN** it is "a, b"
  - **THEN** it gives a and b' "$example" '(.tasks | length) == 1 and (.tasks[0].checks | length) == 2 and .commands.architecture == null'

refuses "wrong number" "${design/Requirement 1, Read/Requirement 7, Read}" 'Task 2: Requirement 7 is not in the specification.'
refuses "wrong scenario number" "${design/Scenario 1.2/Scenario 1.3}" 'Task 2: Scenario 1.3 is not in the specification.'
refuses "wrong name" "${design/Read labels:/Read the labels:}" 'Task 2: Requirement 1 is named "Read labels" in the specification, not "Read the labels".'
refuses "wrong name in a contribution" "${design/Requirement 2, Keep names: all of them/Requirement 2, Keep names}" 'Task 1: Requirement 2 is named'
refuses "citation that is not bold" "${design/'**Requirement 1, Read labels:**'/Requirement 1, Read labels:}" 'Task 2: cannot read'
for part in Needs Files Interface Context Check; do
  refuses "missing $part" "$(awk -v p="- **$part:**" 'index($0, p) == 1 && !done { skip = done = 1; next } skip && /^  - / { next } { skip = 0; print }' <<<"$design")" "Task 1: has no \"$part\"."
done
refuses "missing command" "${design/'  - **Architecture:** none'/}" 'Commands: has no "Architecture".'
refuses "command in words" "${design/'`make test`'/run make test}" 'Commands: cannot read'
refuses "missing result" "${design/It prints the list./}" 'Task 2: does not say what exists when it is done.'
refuses "empty part" "${design/  - One per line./}" 'Task 2: has nothing readable in "Context".'
refuses "repeated part" "${design/'- **Files:** none'/$'- **Files:** none\n- **Files:** none'}" 'Task 2: has "Files" more than once.'
refuses "unknown part" "${design/'- **Large:**'/'- **Why:**'}" 'Task 2: cannot read "- **Why:** it is a rename.".'
refuses "file without backticks" "${design/'`b.sh`'/b.sh}" 'Task 1: cannot read'
refuses "needs that are not numbers" "${design/'**Needs:** 1'/'**Needs:** the first'}" 'Task 2: cannot read'
refuses "loose line" "${design/  - One per line./$'  - One per line.\nLoose.'}" 'Task 2: cannot read "Loose.".'
refuses "task out of sequence" "${design/'### 2.'/'### 3.'}" 'Task 2: has the number 3; number the tasks from 1, in order.'
refuses "old format" $'## Design\n\nx\n\n## Tasks\n\n1. **A.** b' 'Before the first task: cannot read'
refuses "no tasks" $'## Design\n\nx' 'The design has no task'

[[ $fails == 0 ]] && echo "All passed." || { echo "$fails failed."; exit 1; }
