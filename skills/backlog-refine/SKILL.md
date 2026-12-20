---
name: backlog-refine
description: Refine one GitHub backlog issue in backlog:intake, named by the user or chosen from a list, into a functional specification with scope, requirements, and acceptance scenarios, attached to the issue as spec.md, recommending what is missing and splitting it when it holds more than one story. Show one preview and wait for approval before writing.
disable-model-invocation: true
---

# Backlog refine

Follow [docs/github-issues.md](../../docs/github-issues.md) for the repository, tools, documents, labels, issue types, and writes, and [docs/partnership.md](../../docs/partnership.md) for how you work with the user. Read [docs/refinement.md](../../docs/refinement.md) before drafting: the specification follows its format, and its story definition, and it meets the [definition of ready](../../docs/definition-of-ready.md).

## Input

An issue is ready for refinement when it is open in `lane:backlog` with `backlog:intake` as its sole `backlog:` label and has no `question` label. Refine one issue at a time: the one the user names by number or link. If the user names none, list the issues that meet those conditions, each with its number, title, and playbook, and ask which one to refine; do not pick one yourself. If the named issue is not ready, say why. A closed issue that still has `backlog:intake` and has sub-issues is an interrupted split: confirm each sub-issue is open in `backlog:refined` and that the parent has the comment listing them, then replace its `backlog:intake` with `backlog:refined` and verify.

## Plan the specification

Read the issue's title, body, documents, type, areas, and discussion, and the issues it links to. The type is its [playbook](../../docs/playbooks.md); if it is neither `Feature` nor `Bug`, recommend one of them. If the repository does not have that type, say so, write nothing to GitHub, and stop. Read the repository's code and docs for its areas as far as needed to ground the scope and requirements in how the system behaves today. Do not design the solution: requirements say what must happen, not how.

An issue that [the plan](../build-plan/SKILL.md) or the [build loop](../build-loop/SKILL.md) returned already has a `spec.md`, and a comment says what is wrong with it. Treat that specification and comment, with the body, as the intake text below: settle the problem and keep what still holds. A `spec.md` with no such comment comes from an interrupted run: start from it, and correct what no longer matches.

Draft the specification in the format of [docs/refinement.md](../../docs/refinement.md) for the issue's playbook. Write the content in English, as [docs/language.md](../../docs/language.md) requires, translating the issue if it is in another language. List what the draft still lacks to meet [Ready](../../docs/definition-of-ready.md), such as an unclear outcome, a requirement that cannot be checked from its text or a scenario, or, for a bug, steps to reproduce. Fill each gap the repository settles. For each remaining one, recommend an answer with its trade-offs and raise them all in one message, as [partnership.md](../../docs/partnership.md) describes; recommendations say what the story must do, not how to build it. Put each settled answer where [docs/refinement.md](../../docs/refinement.md#requirements-and-scenarios) says it goes. If an answer is not available now, plan a clarification question for the issue instead.

Compare the draft with the intake text and discussion. List anything relevant that the draft leaves out, so the user approves dropping it.

A refined issue is one [story](../../docs/refinement.md#story): the smallest end-to-end delivery that gives the user a behavior they can use and see. If the requirements hold more than one behavior the user could use separately, plan a split: one child per story, each with a title, a body with the part of the original idea it covers, its own specification, the parent's type, and the areas it touches. Each child repeats the context it needs. Do not split by code size or by technical layer: breaking a story into tasks belongs to the steps after refinement. Count the draft's requirements too. With 8 to 10, recommend a split by the same rules, one child per story and never by code size or technical layer, and show its proposed children in the preview; the user may decline it and keep a single issue. Above 10, the preview proposes the split rather than a single spec, since the hook blocks `backlog:refined` for that spec. If the requirements cannot be split into stories the user could use separately, say so in the preview.

## Review with the user

Show one preview. Start with your understanding of what is being built in a few lines. Then show the target repository, the issue link, and either the full specification, saying whether it creates `spec.md` or updates it, or, for a split, each child's title, full body, full specification, type, areas, and labels, and the comment that will go on the parent. For a recommended split, show it together with the single spec it replaces, so the user can pick either; with 8 to 10 requirements, the user may decline the split and approve the single spec, which is then applied and refined as one issue in `backlog:refined`. For a clarification question, show the exact comment instead. If the issue's type will be set or changed, show the old and new type and why. Show what from the intake is dropped. For each specification, show each [Ready](../../docs/definition-of-ready.md) item and where the specification meets it, such as the section or requirement that does; mark an item you cannot point to as not met, and do not call the specification ready while any is. The hook does not ask for a scenario per requirement, so list the requirements that have none and say how each can be checked from its own text. Say which needed labels are missing from the repository. Ask whether the preview reflects the user's intent and whether to apply it.

Wait for explicit approval of that preview before changing anything, even if the initial request asked you to refine. If the user requests edits, show the updated preview and obtain approval for that version.

## Apply and verify

After approval, create only the approved missing labels. Reread the issue and its documents, and confirm its body, `spec.md`, type, labels, and eligibility still match what you planned from; if they changed, plan again. If the approved preview sets the issue's type, set and verify it first, in its own command. Verify each write as [github-issues.md](../../docs/github-issues.md#writes) describes, allowing only line-ending normalization for bodies and documents.

- **Clarification needed.** Post the question as a comment, leaving the body and documents unchanged. Keep `backlog:intake` and add `question`. Verify the comment and labels. Refinement skips the issue until someone answers and removes `question`.
- **Refined.** Write the approved specification to `spec.md`, leaving the title and body unchanged. Then, in a separate command, replace `backlog:intake` with `backlog:refined`. Verify the document, title, body, type, labels, and open status.
- **Split.** Before creating a child, list the issue's sub-issues and reuse one with the planned title and body, completing what it lacks. Create each remaining child open in `lane:backlog` with its body, type, and areas, add it as a sub-issue of the parent, write its `spec.md`, and then add `backlog:refined` in a separate command for each child. Leave the parent's title, body, and documents unchanged. Verify each child's body, `spec.md`, type, labels, and sub-issue link. Once all children are verified, comment on the parent listing them, close the parent as completed, then replace its `backlog:intake` with `backlog:refined`, so an open issue in `backlog:refined` is always ready for the next step. Verify the comment, labels, and closed status.

The plugin's hook checks the issue's type and `spec.md` on GitHub before `backlog:refined` is added, and blocks the command and comments on the issue if the type is neither `Feature` nor `Bug` or the document's structure is wrong. It also blocks a command that changes the type and adds the label together. It checks one issue per command: run `gh issue edit <issue> --add-label backlog:refined` once per issue, with the number right after `edit` and other flags, such as `-R`, after it. If it blocks because of the document, fix `spec.md`, show the fix to the user, and add the label again. It skips a closed issue, so close the parent of a split before adding the label to it.

If a child's creation is uncertain, list the sub-issues again and look for a matching issue created without the sub-issue link before trying another write. If a match is ambiguous, stop and report the uncertainty.

## Report

Return the link of every issue refined, created, or asked about, and whether verification passed.
