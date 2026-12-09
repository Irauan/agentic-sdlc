# Refined issue format

Refinement rewrites an issue's body into a functional specification: what the work must do and how to tell it is done, not how to build it. The body is the contract for the steps that follow, which read only the body. It must stand on its own: whatever mattered in the intake text and the discussion is carried into it. The intake text remains in the issue's edit history.

Write the content in English, as [language.md](language.md) requires. Keep the headings and the bold keywords below exactly as written, so the next steps and the check can find them.

```markdown
## Story

**As a** <who uses the behavior>, **I want** <the behavior>, **so that** <the benefit>.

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

## Story

A refined issue is one story. A story is the smallest end-to-end delivery that gives the user a behavior they can use and see. It includes everything that behavior needs to work, and nothing more: if the screen exists, the story is the button with its behavior; if it does not, the story is the screen with the button. A part the user cannot use on its own, such as a table or an endpoint, is a task of a story, not a story.

The user is whoever uses the behavior, such as a repository maintainer for a change to a tool. For a bug, the behavior is the correct one, restored.

An issue that holds more than one behavior the user could use separately is split, one story per behavior. Size in code is not a reason to split: the steps after refinement break a story into tasks.

## Sections by playbook

| Section | `playbook:feature` | `playbook:bug` |
|---------|--------------------|----------------|
| Story | Required | Required |
| Context | Required | Required |
| Scope | Required | Required |
| Out of scope | When something could be expected | When something could be expected |
| Requirements | Required | Required: the correct behavior |
| Reproduction | Omit | Required |
| Dependencies | When there are any | When there are any |
| Decisions | When questions were settled | When questions were settled |

Omit a section that does not apply instead of leaving it empty.

## Ready

An issue is refined when it meets every item below. The plugin's hook runs [check-refined.sh](../scripts/check-refined.sh) before `backlog:refined` is added: it blocks the label and comments on the issue when the structure is wrong, such as a missing section, a story without **As a**, **I want**, and **so that**, a requirement without a scenario, or a scenario without **WHEN** and **THEN**. It checks structure only; the rest is judgment, shown with its evidence in the refinement preview.


- Every required section of its playbook is present.
- It is one story.
- Every requirement has at least one scenario, and every scenario can be checked by observing the system, without relying on how it is built.
- A bug has a scenario that fails on the current behavior and passes once it is fixed.
- No open question remains.
- Every relevant detail of the intake text and discussion, such as constraints, links, and examples, is in the body or was dropped with the user's approval.
- No technical design is prescribed beyond constraints the user stated.
