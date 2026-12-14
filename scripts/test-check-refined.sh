#!/usr/bin/env bash
# Self-check for check-refined.sh: run with `bash scripts/test-check-refined.sh`.
set -uo pipefail
check="$(dirname "$0")/check-refined.sh"
fails=0
expect() { # expect <pass|fail> <playbook> <name> <body>
  if out=$(printf '%s\n' "$4" | bash "$check" "$2"); then got=pass; else got=fail; fi
  if [[ $got == "$1" ]]; then echo "ok   $3"; else echo "FAIL $3 (expected $1)"; echo "$out"; fails=$((fails+1)); fi
}
feature='## Story

**As a** maintainer, **I want** to refine one issue, **so that** it is ready to build.

## Context

Why.

## Scope

- One issue.

## Requirements

1. **Pick an issue.** The skill asks which issue to refine.
2. **One at a time.** The skill refines a single issue.'
scenarios='## Acceptance scenarios

- **No issue named (1)**
  - **WHEN** the user names no issue
  - **THEN** the skill lists the ready issues
- **Two issues named (2)**
  - **WHEN** the user names two issues
  - **THEN** the skill asks which one comes first'
reproduction='## Reproduction

- **Steps:** run it
- **Expected:** a list
- **Actual:** nothing
- **Environment:** 0.5.0'
full="$feature

$scenarios"
expect pass feature "valid feature" "$full"
expect pass feature "feature without scenarios" "$feature"
expect pass bug "valid bug" "$full

$reproduction"
expect fail bug "bug without scenarios" "$feature

$reproduction"
expect fail bug "bug without reproduction" "$full"
expect fail feature "feature with reproduction" "$feature

## Reproduction

- **Steps:** x"
expect fail feature "missing story statement" "${feature/\*\*so that\*\*/so that}"
expect fail feature "scenario without THEN" "${full/- \*\*THEN\*\*/- then}"
expect fail feature "last scenario without WHEN" "${full/- \*\*WHEN\*\* the user names two/- the user names two}"
expect fail feature "scenario without a requirement number" "${full/ (1)/}"
expect fail feature "scenario citing a missing requirement" "${full/(2)/(3)}"
expect fail feature "scenario citing requirement 0" "${full/(2)/(0)}"
expect fail feature "requirement without a bold name" "${full/\*\*Pick an issue.\*\*/Pick an issue.}"
expect fail feature "requirement without text" "${full/ The skill asks which issue to refine./}"
expect fail feature "repeated requirement number" "${full/2. \*\*One/1. **One}"
expect fail feature "requirements as bullets" "${full/1. \*\*Pick/- **Pick}"
expect fail feature "requirements without an item" "${feature%%1. *}  Indented text."
expect fail feature "scenarios without an item" "$feature

## Acceptance scenarios

  - **WHEN** x
  - **THEN** y"
expect fail feature "old format" "${feature%%1. *}### Requirement: Pick an issue

The skill asks which issue to refine.

#### Scenario: No issue named

- **WHEN** the user names no issue
- **THEN** the skill lists the ready issues"
[[ $out == "- Old format: "* && $out != *$'\n'* ]] || { echo "FAIL old format should give one problem that says what to change"; echo "$out"; fails=$((fails+1)); }
expect fail feature "unknown section" "$feature

## Additional context

More."
expect fail feature "empty section" "$feature

## Dependencies"
expect fail feature "decisions section" "$full

## Decisions

- Keep it short."
[[ $out == '- Section "Decisions" is no longer used; move its content into the requirements, Scope, Out of scope, or Context.' ]] || { echo "FAIL decisions section should give one problem that says where to move its content"; echo "$out"; fails=$((fails+1)); }
ten="$feature"; for i in 3 4 5 6 7 8 9 10; do ten="$ten
$i. **Step $i.** The skill does step $i."; done
expect pass feature "ten requirements" "$ten"
[[ -z $out ]] || { echo "FAIL ten requirements should print nothing"; echo "$out"; fails=$((fails+1)); }
expect fail feature "eleven requirements" "$ten
11. **Step 11.** The skill does step 11."
[[ $out == '- The spec has 11 requirements; a story has at most 10. Split it into smaller stories.' ]] || { echo "FAIL eleven requirements should give one problem with the count that says to split the story"; echo "$out"; fails=$((fails+1)); }
expect fail feature "open marker" "${feature/Why./Why. TBD}"
expect fail feature "missing scope" "${feature/\#\# Scope/\#\# Dependencies}"
expect fail other "unknown playbook" "$feature"
exit $fails
