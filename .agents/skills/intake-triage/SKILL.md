---
name: intake-triage
description: Classify and split released Agentic SDLC intake issues into feature or bug work items while preserving source context. Use to triage a ready GitHub intake or resume its triage.
---

# Intake Triage

Follow [docs/github-issues.md](../../../docs/github-issues.md) for the repository, tools, labels, and writes. Playbooks are listed in [docs/playbooks.md](../../../docs/playbooks.md).

An issue is ready for triage when it is open in `lane:backlog` with `backlog:intake` as its sole `backlog:` label and has no `question` label. To triage a repository, select issues that meet those conditions. A closed issue that still has `backlog:intake` and has sub-issues is an interrupted split: verify its sub-issues against the source, then finish the last step of **Several items**.

## Plan the triage

Read the title, body, and relevant clarifications from the issue discussion. Identify independently acceptable outcomes. Keep changes together when they have one outcome. Search the repository's issues for ones that already cover each item; such an item is a duplicate and is not created. If every item is a duplicate, the whole intake is a duplicate. Choose a playbook for each remaining item, and one or more areas from the repository's `area:` labels; if no existing area fits, propose a new `area:` label with a description of what it covers. Ask a focused question if ambiguity affects the split, playbook, or areas. Carry open implementation questions into the relevant item's context.

For each item, choose complete passages from the source. A single item keeps the source's title; give each child of a split its own title. Account for every nonblank line of the source body across the items, duplicates included. Copy the passages verbatim and in their original order, preserving lists, links, code, and rationale. Repeat shared context in each applicable item. Include any relevant clarification from the discussion. Show the proposed disposition and, for each item, its title, playbook, areas, and passages; for a duplicate item, the existing issue instead. Wait for explicit approval of that plan before changing any issue, even if the initial request asked you to triage. If the user requests edits, show the updated plan and obtain approval for that version.

## Apply and verify

After approval, reread the source and confirm its title, body, and eligibility still match the plan.

- **Clarification needed.** Post the question as a comment on the source, leaving its body unchanged. Keep `backlog:intake` and add `question`. Verify the question and labels. Triage skips the intake until someone answers and removes `question`.
- **Duplicate.** Comment on the source with a link to the existing issue. Add `duplicate`, replace `backlog:intake` with `backlog:triaged`, and close the source as a duplicate of the existing issue. Verify the comment, labels, and closed status.
- **Duplicate items.** When only some items are duplicates, first comment on the source naming each duplicate item and the existing issue it duplicates, and say that is why it was not created. Verify the comment, then apply **One item** or **Several items** to the remaining items. When resuming, look for this comment before posting it again.
- **One item.** Keep the original issue open. Keep `lane:backlog` and replace `backlog:intake` with `backlog:triaged`. Apply the selected playbook and areas, and preserve the original text. Verify the resulting labels and issue status.
- **Several items.** For each item, create an open issue in the source repository whose body is the selected passages, with `lane:backlog`, `backlog:triaged`, the selected playbook, and areas, and add it as a sub-issue of the source. Leave the source's title and body unchanged. Verify each child's body, labels, and sub-issue link. Once all children are verified, close the source, then replace its `backlog:intake` with `backlog:triaged`, so an open source never sits in `backlog:triaged`. Verify the final labels and closed status.

Before creating a child, list the source's sub-issues and reuse one with the planned title and passages. If a creation is uncertain, list the sub-issues again and look for a matching issue created without the sub-issue link before trying another write. If a match is ambiguous, stop and report the uncertainty. If the source changes during a split, leave it open and review the existing sub-issues before continuing.
