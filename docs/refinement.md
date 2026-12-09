# Refined issue format

Refinement rewrites an issue's body into a functional specification: what the work must do and how to tell it is done, not how to build it. The body is the contract for the steps that follow, which read only the body. It must stand on its own: whatever mattered in the intake text and the discussion is carried into it. The intake text remains in the issue's edit history.

Write the content in the language of the issue. Keep the headings below exactly as written, in English, so the next steps can find each section.

```markdown
## Context

Why this work exists and the outcome it should produce, for someone who never saw the intake.

## Scope

- What this item delivers.

## Out of scope

- What this item does not deliver, when anyone could expect it to.

## Requirements

### Requirement: <name>

What the system must do, observable from outside, such as by a user or another system.

#### Scenario: <name>

- **WHEN** <a condition or action>
- **THEN** <an observable result>

## Reproduction

- **Steps:** <how to trigger the failure>
- **Expected:** <correct behavior>
- **Actual:** <observed behavior>
- **Environment:** <version, platform, configuration>

## Dependencies

- <a linked issue or external condition this item needs>

## Decisions

- <a question settled during refinement, its answer, and who gave it>
```

## Sections by playbook

| Section | `playbook:feature` | `playbook:bug` |
|---------|--------------------|----------------|
| Context | Required | Required |
| Scope | Required | Required |
| Out of scope | When something could be expected | When something could be expected |
| Requirements | Required | Required: the correct behavior |
| Reproduction | Omit | Required |
| Dependencies | When there are any | When there are any |
| Decisions | When questions were settled | When questions were settled |

Omit a section that does not apply instead of leaving it empty.

## Ready

An issue is refined when:

- Every required section of its playbook is present.
- Every requirement has at least one scenario, and every scenario can be checked by observing the system, without relying on how it is built.
- A bug has a scenario that fails on the current behavior and passes once it is fixed.
- No open question remains.
- Every relevant detail of the intake text and discussion, such as constraints, links, and examples, is in the body or was dropped with the user's approval.
- No technical design is prescribed beyond constraints the user stated.
