#!/usr/bin/env bash
# Self-check for check-design.sh: run with `bash scripts/test-check-design.sh`.
set -uo pipefail
shopt -s lastpipe # so that a failure inside a pipe is counted
check="$(cd "$(dirname "$0")" && pwd)/check-design.sh"
tmp=$(mktemp -d); trap 'cd /; rm -rf "$tmp"' EXIT
cd "$tmp" && git init -q . && touch old.sh
fails=0
bad() { echo "FAIL $1"; echo "$2"; fails=$((fails+1)); }
spec='## Requirements

1. **One.** First.
2. **Two.** Second.

## Acceptance scenarios

- **Edge (2)**
  - **WHEN** a
  - **THEN** b'
task() { # task <number> <needs> <files> <checks, separated by |> [contribution] [reason for being large]
  printf '### %s. Task %s\n\nIt exists.\n\n- **Needs:** %s\n- **Files:** %s\n' "$1" "$1" "$2" "$3"
  [[ -z ${6:-} ]] || printf -- '- **Large:** %s\n' "$6"
  printf -- '- **Interface:**\n  - Used.\n- **Context:**\n  - Known.\n'
  [[ -z ${5:-} ]] || printf -- '- **Part of:**\n  - %s\n' "$5"
  printf -- '- **Check:**\n'; tr '|' '\n' <<<"$4" | sed 's/^/  - /'; echo
}
design() { printf '## Design\n\n- **Commands:**\n  - **Tests:** none\n  - **Architecture:** none\n  - **Start:** none\n\n## Tasks\n\n'; cat; }
one='**Requirement 1, One:** x' two='**Requirement 2, Two:** x' edge='**Scenario 2.1, Edge:** x'
run() { printf '%s\n' "$spec" > spec.md; design > design.md; bash "$check" spec.md design.md 2>&1; }
passes() { # passes <name> <text in the output>, with the tasks on stdin
  local out; if out=$(run) && [[ $out == *"$2"* && ( -n $2 || -z $out ) ]]; then echo "ok   $1"; else bad "$1" "$out"; fi
}
refuses() { # refuses <name> <problem>, with the tasks on stdin
  local out; if out=$(run) || [[ $(grep -c '^- ' <<<"$out") != 1 || $out != *"$2"* ]]; then bad "$1 (expected only: $2)" "$out"; else echo "ok   $1"; fi
}

{ task 1 none '`old.sh`, `new.sh` (new)' "$one" 'Requirement 2, Two'; task 2 1 '`new.sh`' "$two|$edge"; } | passes "a good design" ""
{ task 1 none none "$one"; task 2 1 none "$two"; } | refuses "a scenario that no task completes" 'Scenario 2.1, Edge: no task completes it.'
{ task 1 none none "$one|$two|$edge"; task 2 1 none "$two"; } | refuses "a requirement completed twice" 'Requirement 2, Two: tasks 1 and 2 complete it'
{ task 1 none none "$one|$two|$edge"; task 2 1 none Plain 'Requirement 2, Two'; } | refuses "a contribution after the end" 'Task 2, Task 2, contributes to Requirement 2, Two, and no later task completes it.'
{ task 1 2 none "$one"; task 2 none none "$two|$edge"; } | refuses "a need that comes later" 'Task 1, Task 1, needs task 2, which does not come before it.'
{ task 1 none '`gone.sh`' "$one|$two|$edge"; } | refuses "a missing file not marked as new" 'has the file gone.sh, which does not exist'
{ task 1 none '`old.sh` (new)' "$one|$two|$edge"; } | passes "a file marked as new that already exists" ""
{ task 1 none '`a` (new), `b` (new), `c` (new), `t` (new, test), `u` (new, test)' "$one|$two|$edge"; } | passes "tests do not count for the limit" ""
many=$(for i in $(seq 20); do printf '`f%s` (new), ' "$i"; done)
{ task 1 none "${many%, }" "$one|$two|$edge"; } | refuses "twenty files without a reason" 'touches 20 files, and the limit is 3'
{ task 1 none "${many%, }" "$one|$two|$edge" '' 'it is a rename.'; } | passes "twenty files with a reason, which is printed" 'Task 1, Task 1, is large: it is a rename.'
short=$spec
spec=${spec/2. \*\*Two/$'2. **A.** x\n3. **B.** x\n4. **C.** x\n5. **D.** x\n6. **Two'}; spec=${spec/(2)/(6)}
all="$one|**Requirement 2, A:** x|**Requirement 3, B:** x|**Requirement 4, C:** x|**Requirement 5, D:** x"
{ task 1 none none "$all"; task 2 none none "**Requirement 6, Two:** x|**Scenario 6.1, Edge:** x"; } | passes "five requirements" ""
{ task 1 none none "$all|**Requirement 6, Two:** x"; task 2 none none "**Scenario 6.1, Edge:** x"; } | refuses "more than five" 'completes 6 requirements and scenarios, and the limit is 5'
spec=$short

task 1 none none "$one|$two|$edge" | sed '/Context/,/Known/d' | refuses "a task without a part" 'Task 1: has no "Context".'
design() { printf '## Design\n\n- **Commands:**\n  - **Tests:** none\n  - **Architecture:** none\n\n## Tasks\n\n'; cat; }
task 1 none none "$one|$two|$edge" | refuses "a design without a command" 'Commands: has no "Start".'
design() { printf '## Design\n\n- **Commands:**\n  - **Tests:** none\n  - **Architecture:** none\n  - **Start:** none\n\n## Tasks\n\n'; cat; }

# Two tasks need nothing. One is needed by two tasks that nothing needs, and the other by one that three others need.
{ task 1 none none "$one"; task 2 none none "$two"; task 3 1 none "$edge"; task 4 1 none Plain; task 5 2 none Plain; task 6 5 none Plain; task 7 5 none Plain; task 8 5 none Plain; } \
  | refuses "the wrong order" 'Task 2, Task 2, unblocks 4 tasks, so it comes before Task 1, Task 1, which unblocks 2.'
{ task 1 none none "$two"; task 2 1 none Plain; task 3 none none "$one"; task 4 2 none Plain; task 5 2 none Plain; task 6 2 none Plain; task 7 3 none "$edge"; task 8 3 none Plain; } \
  | passes "the right order" ""
[[ $fails == 0 ]] && echo "All passed." || { echo "$fails failed."; exit 1; }
