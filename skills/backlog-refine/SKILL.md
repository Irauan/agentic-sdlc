---
name: backlog-refine
description: Refine one GitHub backlog issue in backlog:intake, named by the user or chosen from a list, into a functional specification with scope, requirements, and acceptance scenarios, recommending what is missing and splitting it when it holds more than one story. Show one preview and wait for approval before writing.
---

# Backlog refine

Follow [docs/github-issues.md](../../docs/github-issues.md) for the repository, tools, labels, and writes, and [docs/partnership.md](../../docs/partnership.md) for how you work with the user. Read [docs/refinement.md](../../docs/refinement.md) before drafting: the refined body follows its format, its story definition, and its Ready list.

## Input

An issue is ready for refinement when it is open in `lane:backlog` with `backlog:intake` as its sole `backlog:` label and has no `question` label. Refine one issue at a time: the one the user names by number or link. If the user names none, list the issues that meet those conditions, each with its number, title, and playbook, and ask which one to refine; do not pick one yourself. If the named issue is not ready, say why. A closed issue that still has `backlog:intake` and has sub-issues is an interrupted split: confirm each sub-issue is open in `backlog:refined` and that the parent has the comment listing them, then replace its `backlog:intake` with `backlog:refined` and verify.

## Plan the specification

Read the issue's title, body, playbook, areas, and discussion, and the issues it links to. Read the repository's code and docs for its areas as far as needed to ground the scope and requirements in how the system behaves today. Do not design the solution: requirements say what must happen, not how.

An issue that [design](../backlog-design/SKILL.md) returned already has a specification, and a comment says what is wrong with it. Treat that specification and comment as the intake text below: settle the problem, keep what still holds, and leave out any `## Design` and `## Tasks`.

Draft the body in the format of [docs/refinement.md](../../docs/refinement.md) for the issue's playbook. Write the content in English, as [docs/language.md](../../docs/language.md) requires, translating the issue if it is in another language. List what the draft still lacks to meet [Ready](../../docs/refinement.md#ready), such as an unclear outcome, a requirement that cannot be checked from its text or a scenario, or, for a bug, steps to reproduce. Fill each gap the repository settles. For each remaining one, recommend an answer with its trade-offs and raise them all in one message, as [partnership.md](../../docs/partnership.md) describes; recommendations say what the story must do, not how to build it. Record each settled question under **Decisions**. If an answer is not available now, plan a clarification question for the issue instead.

Compare the draft with the intake text and discussion. List anything relevant that the draft leaves out, so the user approves dropping it.

A refined issue is one [story](../../docs/refinement.md#story): the smallest end-to-end delivery that gives the user a behavior they can use and see. If the requirements hold more than one behavior the user could use separately, plan a split: one child per story, each with its own body in the refined format, a title, the parent's playbook, and the areas it touches. Each child repeats the context it needs. Do not split by code size or by technical layer: breaking a story into tasks belongs to the steps after refinement.

## Review with the user

Show one preview. Start with your understanding of what is being built in a few lines. Then show the target repository, the issue link, and either the full new body, or, for a split, each child's title, full body, playbook, areas, and labels, and the comment that will go on the parent. For a clarification question, show the exact comment instead. Show what from the intake is dropped. For each body, show each [Ready](../../docs/refinement.md#ready) item and where the body meets it, such as the section or requirement that does; mark an item you cannot point to as not met, and do not call the body ready while any is. The hook does not ask for a scenario per requirement, so list the requirements that have none and say how each can be checked from its own text. Say which needed labels are missing from the repository. Ask whether the preview reflects the user's intent and whether to apply it.

Wait for explicit approval of that preview before changing anything, even if the initial request asked you to refine. If the user requests edits, show the updated preview and obtain approval for that version.

## Apply and verify

After approval, create only the approved missing labels. Reread the issue and confirm its body, labels, and eligibility still match what you planned from; if they changed, plan again. Verify each write as [github-issues.md](../../docs/github-issues.md#writes) describes, allowing only line-ending normalization for bodies.

- **Clarification needed.** Post the question as a comment, leaving the body unchanged. Keep `backlog:intake` and add `question`. Verify the comment and labels. Refinement skips the issue until someone answers and removes `question`.
- **Refined.** Replace the body with the approved one, keeping the title. Then, in a separate command, replace `backlog:intake` with `backlog:refined`. Verify the body, labels, and open status.
- **Split.** Before creating a child, list the issue's sub-issues and reuse one with the planned title and body. Create each remaining child open in `lane:backlog` with its playbook and areas, add it as a sub-issue of the parent, and then add `backlog:refined` in a separate command. Leave the parent's title and body unchanged. Verify each child's body, labels, and sub-issue link. Once all children are verified, comment on the parent listing them, close the parent as completed, then replace its `backlog:intake` with `backlog:refined`, so an open issue in `backlog:refined` is always ready for the next step. Verify the comment, labels, and closed status.

The plugin's hook checks the body on GitHub before `backlog:refined` is added, and blocks the command and comments on the issue if its structure is wrong. If it blocks, fix the body, show the fix to the user, and add the label again. It skips a closed issue, so close the parent of a split before adding the label to it.

If a child's creation is uncertain, list the sub-issues again and look for a matching issue created without the sub-issue link before trying another write. If a match is ambiguous, stop and report the uncertainty.

## Report

Return the link of every issue refined, created, or asked about, and whether verification passed.
