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

### Requirement: Pick an issue

The skill asks which issue to refine.

#### Scenario: No issue named

- **WHEN** the user names no issue
- **THEN** the skill lists the ready issues'
expect pass feature "valid feature" "$feature"
expect pass bug "valid bug" "$feature

## Reproduction

- **Steps:** run it
- **Expected:** a list
- **Actual:** nothing
- **Environment:** 0.5.0"
expect fail bug "bug without reproduction" "$feature"
expect fail feature "feature with reproduction" "$feature

## Reproduction

- **Steps:** x"
expect fail feature "missing story statement" "${feature/\*\*so that\*\*/so that}"
expect fail feature "scenario without THEN" "${feature/- \*\*THEN\*\*/- then}"
expect fail feature "requirement without scenario" "${feature%%#### Scenario*}"
expect fail feature "unknown section" "$feature

## Additional context

More."
expect fail feature "empty section" "$feature

## Decisions"
expect fail feature "open marker" "${feature/Why./Why. TBD}"
expect fail feature "missing scope" "${feature/\#\# Scope/\#\# Dependencies}"
expect fail other "unknown playbook" "$feature"
exit $fails
