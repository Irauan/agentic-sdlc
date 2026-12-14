# Refined issue format

Refinement turns an issue into a functional specification: what the work must do and how to tell it is done, not how to build it. The specification is attached to the issue as [`spec.md`](github-issues.md#documents), and the issue's body keeps the original idea. `spec.md` is the contract for the steps that follow, which treat only it as the specification. It must stand on its own: whatever mattered in the intake text and the discussion is carried into it.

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

1. **<Name>.** What the system must do, observable from outside, such as by a user or another system, in one or two sentences.
2. **<Name>.** <the next requirement>

## Acceptance scenarios

- **<Name> (<number of its requirement>)**
  - **WHEN** <a condition or action>
  - **THEN** <an observable result>

## Reproduction

- **Steps:** <how to trigger the failure>
- **Expected:** <correct behavior>
- **Actual:** <observed behavior>
- **Environment:** <version, platform, configuration>

## Dependencies

- <a linked issue or external condition this item needs>
```

## Story

A refined issue is one story. A story is the smallest end-to-end delivery that gives the user a behavior they can use and see. It includes everything that behavior needs to work, and nothing more: if the screen exists, the story is the button with its behavior; if it does not, the story is the screen with the button. A part the user cannot use on its own, such as a table or an endpoint, is a task of a story, not a story.

The user is whoever uses the behavior, such as a repository maintainer for a change to a tool. For a bug, the behavior is the correct one, restored.

An issue that holds more than one behavior the user could use separately is split, one story per behavior. Size in code is not a reason to split: the steps after refinement break a story into tasks.

## Requirements and scenarios

The requirements are one short list, so a reader sees everything the work must do at a glance. Number them from 1, in order.

Write a scenario only when it adds something its requirement does not say, such as an edge case or a failure. Do not write one that repeats its requirement: a requirement without a scenario must be clear enough to check from its own text. Each scenario ends its name with the number of the one requirement it belongs to, such as `- **Interrupted write (1)**`.

A requirement that looks odd or rejects an obvious alternative states why in one sentence, so an agent does not "fix" a deliberate choice.

An answer settled during refinement goes where it acts, not into a list of its own:

- One that changes behavior goes into the requirement, Scope, or Out of scope it settles.
- A reason that matters goes into Context.
- A rejected technical alternative stays out of the spec and is left for the plan's **Rejected** lines.
- A lasting architecture decision stays out of the spec and is left for an ADR, through the `architecture` skill.

## Sections by playbook

The playbook is the issue's [type](playbooks.md).

| Section | `Feature` | `Bug` |
|---------|-----------|-------|
| Story | Required | Required |
| Context | Required | Required |
| Scope | Required | Required |
| Out of scope | When something could be expected | When something could be expected |
| Requirements | Required | Required: the correct behavior |
| Acceptance scenarios | When one adds something | Required: at least one |
| Reproduction | Omit | Required |
| Dependencies | When there are any | When there are any |

Omit a section that does not apply instead of leaving it empty.

## Ready

An issue is refined when it meets every item below. The plugin's hook runs [check-refined.sh](../scripts/check-refined.sh) before `backlog:refined` is added: it blocks the label and comments on the issue when the structure is wrong, such as a missing section, a story without **As a**, **I want**, and **so that**, requirements that are not a numbered list, a scenario without **WHEN**, **THEN**, or the number of an existing requirement, a bug without a scenario, or more than 10 requirements. It skips closed issues, since the closed parent of a split gets no `spec.md`. It takes the playbook from the issue's type and reads `spec.md`, and also blocks the label when the type is neither `Feature` nor `Bug`, or when the document is missing or repeated. It checks structure only; the rest is judgment, shown with its evidence in the refinement preview.


- Every required section of its playbook is present.
- It is one story.
- It has at most 10 requirements; one with 8 to 10 is recommended for a split.
- Every requirement and scenario can be checked by observing the system, without relying on how it is built. A requirement without a scenario is clear enough to check from its own text.
- Every scenario adds something its requirement does not say.
- A bug has a scenario that fails on the current behavior and passes once it is fixed.
- No open question remains.
- Every relevant detail of the intake text and discussion, such as constraints, links, and examples, is in the specification or was dropped with the user's approval.
- No technical design is prescribed beyond constraints the user stated.
