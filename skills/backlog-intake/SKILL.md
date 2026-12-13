---
name: backlog-intake
description: Turn raw software development ideas, including dictated notes and mixed topics, into GitHub backlog issues split by subject, each with a playbook and areas, after checking for duplicates. The ideas come from the chat or from an existing raw issue in backlog:draft. Captures ideas without approval: it states its understanding of each item in one line and writes it, in backlog:intake with what is missing for Ready, asking nothing about those gaps.
---

# Backlog intake

Follow [docs/github-issues.md](../../docs/github-issues.md) for the repository, tools, documents, labels, issue types, and writes, [docs/language.md](../../docs/language.md) for the language of everything you write, and [docs/partnership.md](../../docs/partnership.md) for how you work with the user. Playbooks are listed in [docs/playbooks.md](../../docs/playbooks.md), each with its issue type.

Before planning, check that the repository has the types `Feature` and `Bug`, as [github-issues.md](../../docs/github-issues.md#issue-types) describes. If one is missing, say which, write nothing to GitHub, and stop.

## Input

The ideas come from one of two sources:

- **Chat.** Notes the user writes or dictates in the conversation.
- **Raw issue.** An open issue in `lane:backlog` with `backlog:draft` as its sole `backlog:` label and no `question` label, such as one opened on GitHub. Read its title, body, and relevant clarifications from its discussion. To process a repository's queue, select the issues that meet those conditions.

## Plan the items

Identify the independent subjects in the ideas; each becomes one item. Keep changes together when they have one outcome, and leave splitting by size to refinement.

For each item, write a short title, as [github-issues.md](../../docs/github-issues.md#titles) describes, and a concise body in English, translating the source if it is in another language. Summarize the ideas in your own words. Remove speech fillers, false starts, accidental repetition, and remarks about the conversation or about running the intake itself. Preserve concrete details, links, code, constraints, rationale, and open questions, and repeat shared context in each item it applies to. Keep uncertainty visible: open questions about the content go into the item, for refinement to settle.

Search the repository's issues, other than a raw source issue itself, for ones that already cover each item; such an item is a duplicate and is not created. Issue search does not find text in documents, so search by the idea's subject, and read the `spec.md` of each candidate that has one before deciding. Compare each duplicate with the existing issue, including its `spec.md` and discussion, and note any context the item adds, such as new details, constraints, or rationale. If it adds something, plan an addition with only the new context, saying where it came from (the chat or a link to the source issue): a new **Additional context** section at the end of the existing issue's body if that issue is open in `lane:backlog` with `backlog:draft` or `backlog:intake`, or a comment on it otherwise, so a refined issue or work already under way keeps the idea it was specified from. Choose a playbook for each remaining item, and one or more areas from the repository's `area:` labels; if no existing area fits, propose a new `area:` label with a description of what it covers.

If ambiguity remains in separating the subjects or choosing a playbook or areas, take your best reading, as [partnership.md](../../docs/partnership.md) describes, and state it in your understanding, where the user can correct it later. Ask a question only when no reading can be recommended: in the chat for chat input, or as described in **Apply and verify** for a raw issue.

## Capture

Judge each remaining item against [Ready](../../docs/refinement.md#ready). An item that does not meet Ready is still captured: it is created in `backlog:intake` with the idea, and its body ends with a `## Missing for Ready` section of one short bullet per unmet Ready item, such as "Requirement 2 cannot be checked from its text", "No scenario for a bug", or "Holds more than one story; split it". Ask nothing about those gaps; refinement settles them. An item that holds more than one behavior the user could use separately, as [refinement.md](../../docs/refinement.md#story) defines a story, does not meet Ready: capture it as one issue, do not split it into stories, and say in its **Missing for Ready** that it must be split.

State your understanding in a few lines: how many subjects you found and one line per item saying what it is and whether it becomes a new issue, stays in the source, or duplicates #n. Then write, without showing a preview or waiting for approval: the items, and the additions to the existing issues that items duplicate. Tell the user that each captured issue awaits refinement.

A label missing from the repository, such as a new `area:`, still needs the user's approval before you create it, as [labels.md](../../docs/labels.md) describes. Ask for all of them in one message, write the items that need none of them right away, and write the items that need them only after the answer, without the declined labels.

## Apply and verify

Create only the approved missing labels. Every item ends open in `lane:backlog` with `backlog:intake` as its sole `backlog:` label, its playbook's type, its areas, and no `playbook:` label. Verify each write as [github-issues.md](../../docs/github-issues.md#writes) describes, checking repository, title, body, type, labels, and status against what you planned, allowing only line-ending normalization for the body.

Make the additions to existing issues before the other writes. Before each one, reread the existing issue and skip the addition if its body or comments already contain it, so a rerun does not add it twice.

For chat input, create one issue per item. If some items were duplicates, report each with the existing issue it duplicates.

For a raw issue, first reread it and confirm its title, body, and eligibility still match what you read. Then:

- **Clarification needed.** Post the question as a comment on the issue, leaving its body unchanged. Keep `backlog:draft` and add `question`. Verify the comment and labels. Intake skips the issue until someone answers and removes `question`.
- **Duplicate.** When every item is a duplicate, comment on the issue with a link to each existing issue. Add `duplicate`, replace `backlog:draft` with `backlog:intake`, and close the issue as a duplicate. Verify the comment, labels, and closed status.
- **Items.** Create the new issues first, one per item beyond the one that stays in the source. Then update the source's title and body while it is still in `backlog:draft`, and after that replace `backlog:draft` with `backlog:intake`, set its type, add its areas, and remove a `playbook:` label if it has one. Last, comment on the source listing the issues created from it and any duplicate items with the existing issue each duplicates. Updating the source after the new issues means an interrupted run leaves it in `backlog:draft`, and running intake again finds the issues already created as duplicates.

## Report

Return the link of every issue created or updated, including existing issues that received added context, and for each created issue whether it is refined or awaits refinement. Also return any duplicates found and whether verification passed.
