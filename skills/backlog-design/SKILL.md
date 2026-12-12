---
name: backlog-design
description: Design one GitHub backlog issue in backlog:refined, named by the user or chosen from a list, by recommending a technical approach and breaking the story into ordered, verifiable tasks, attached to the issue as design.md, or return it to refinement when its specification is wrong. Show one preview and wait for approval before writing.
---

# Backlog design

Follow [docs/github-issues.md](../../docs/github-issues.md) for the repository, tools, documents, labels, issue types, and writes, and [docs/partnership.md](../../docs/partnership.md) for how you work with the user. Read [docs/design.md](../../docs/design.md) before drafting: the design follows its format and its Ready list. It also follows the [engineering principles](../../docs/engineering-principles.md) that the table there marks for design.

## Input

An issue is ready for design when it is open in `lane:backlog` with `backlog:refined` as its sole `backlog:` label, has no `question` label, has the type `Feature` or `Bug`, and has a `spec.md`. Design one issue at a time: the one the user names by number or link. If the user names none, list the issues that meet those conditions, each with its number, title, and playbook, and ask which one to design; do not pick one yourself. If the named issue is not ready, say why and change nothing. If what it lacks is the type, say to run [setup](../setup/SKILL.md) when it has a `playbook:` label, or to set the type otherwise.

## Plan the design

Read the issue's title, body, documents, type, areas, and discussion, and the issues it links to. The type is its [playbook](../../docs/playbooks.md), `spec.md` is the specification, and the body is only the original idea; the discussion supplies answers to questions design asked before. Study the code the story touches as deeply as its complexity needs. For a bug, find the root cause and its evidence.

Find the repository's recorded architecture as [docs/architecture-format.md](../../docs/architecture-format.md#finding-the-architecture) says, and read the parts the story touches. Place the new work where it says, even where the existing code differs. Without one, follow the existing code. If the story cannot be built within it, such as when it needs a dependency that a rule forbids, do not design around the rule or record a departure from it: raise it as a decision for the user, with the rule, why the story needs to break it, and a recommended answer, such as revising the architecture first with the [architecture](../architecture/SKILL.md) skill and then designing again.

If the issue already has a `design.md`, an earlier run was interrupted or the issue was returned: start from it, and correct what no longer matches the specification, the code, or the format.

Draft the two sections in the format of [docs/design.md](../../docs/design.md), in English, as [docs/language.md](../../docs/language.md) requires. Recommend one approach. With a recorded architecture, the **Design** section names the parts of it that the story touches, and each task's **Context** has the rules that apply to its files. The [build loop](../build-loop/SKILL.md) gives each task to agents that receive only that task and the text it cites, so write down everything that you learned and that they would have to look for, such as the function to reuse, where it is, and how the repository tests. For each decision that is the user's, recommend an answer with its trade-offs and raise them all in one message, as [partnership.md](../../docs/partnership.md) describes. If an answer is not available now, plan a question for the issue instead.

Design never changes the specification. If the specification is wrong, contradictory, impossible to build, or holds more than one [story](../../docs/refinement.md#story), or if a comment shows that it is, propose returning the issue to refinement instead, with a comment that explains the problem and what refinement needs to settle.

Save the specification and the draft in temporary files, and run `bash "<plugin>/scripts/check-design.sh" <spec file> <design file>` from the repository, where `<plugin>` is the folder two levels above this skill's base directory. Correct what it names and run it again, until it names nothing. Then read each task as someone who has nothing else, and add what is missing to test and build it.

## Review with the user

Show one preview. Start with your understanding of what is being built and how in a few lines. Then show the target repository, the issue link, and the two sections exactly as they will be written, saying whether they create `design.md` or update it. For a question or a return, show the exact comment instead. Show any [Ready](../../docs/design.md#ready) item the design does not meet, and do not call it ready while there is one. Show the same way any principle marked for design that the design breaks, with its number, the place, and why: a design that breaks one is not ready. Show the reason of each task with a **Large** line. Say how the labels change and which needed labels are missing from the repository. Ask whether the preview reflects the user's intent and whether to apply it.

Wait for explicit approval of that preview before changing anything, even if the initial request asked you to design. If the user requests edits, show the updated preview and obtain approval for that version.

## Apply and verify

After approval, create only the approved missing labels. Reread the issue and its documents, and confirm its body, `spec.md`, `design.md`, type, labels, and eligibility still match what you planned from; if they changed, write nothing and plan again. Verify each write as [github-issues.md](../../docs/github-issues.md#writes) describes, allowing only line-ending normalization for bodies and documents.

- **Question.** Post the question as a comment, leaving the body and documents unchanged. Keep `backlog:refined` and add `question`. Verify the comment, body, documents, and labels. Design skips the issue until someone answers and removes `question`.
- **Designed.** Write the approved sections to `design.md`, leaving the title, body, and `spec.md` unchanged. Then, in a separate command, replace `backlog:refined` with `backlog:designed`. Verify both documents, the title, body, labels, and open status. If `design.md` already has the approved sections, only the label changes.
- **Returned.** Post the comment, unless an interrupted run already did, leaving the body and documents unchanged. Then replace `backlog:refined` with `backlog:intake`. Verify the comment, body, documents, labels, and open status. [Backlog refine](../backlog-refine/SKILL.md) can then pull the issue again.

## Report

Return the link of the issue, whether it was designed, returned, or asked about, and whether verification passed.
