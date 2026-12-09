---
name: intake-triage
description: Classify and split released Agentic SDLC intake issues into feature or bug work items while preserving source context. Use to triage a ready GitHub intake or resume its triage.
---

# Intake Triage

Labels follow [docs/labels.md](../../../docs/labels.md). Use GitHub's issue tools or web interface to read and update issues directly. Work in the repository of the current working directory, resolved with `gh repo view --json nameWithOwner`, unless the user names another or gives a full issue link. Read the requested issue and confirm it is open in `lane:backlog` with `backlog:intake` as its sole `backlog:` label. To triage a repository, select issues that meet those same conditions.

## Plan the triage

Read the title, body, and relevant clarifications from the issue discussion. Identify independently acceptable outcomes. Keep changes together when they have one outcome. Choose `playbook:feature` for new behavior and `playbook:bug` for a failure of existing expected behavior. Ask a focused question if ambiguity affects the split or playbook. Carry open implementation questions into the relevant item's context.

For each item, choose a title, playbook, and complete passages from the source. Account for every nonblank line of the source body across the items. Copy the passages verbatim and in their original order, preserving lists, links, code, and rationale. Repeat shared context in each applicable item. Include any relevant clarification from the discussion. Show the proposed disposition and, for each item, its title, playbook, and passages. Wait for explicit approval of that plan before changing any issue, even if the initial request asked you to triage. If the user requests edits, show the updated plan and obtain approval for that version.

## Apply and verify

After approval, reread the source and confirm its title, body, and eligibility still match the plan. Reuse existing labels and prepare any missing labels needed for the approved changes. Preserve unrelated labels.

- **Clarification needed.** Post the question as a comment on the source, leaving its body unchanged. Keep it open with `lane:backlog` and replace `backlog:intake` with `backlog:draft`. Verify the question and labels. The regular intake release can mark it ready after the answer.
- **One item.** Keep the original issue open. Keep `lane:backlog` and replace `backlog:intake` with `backlog:triaged`. Apply the selected playbook and preserve the original text. Verify the resulting labels and issue status.
- **Several items.** Create one open issue per item in the source repository. Include the selected passages and a link to the source issue. Assign `lane:backlog`, `backlog:triaged`, and the selected playbook. Keep the source open until all children have been verified. Append their links to the source while preserving its title and original body, then verify the links. Close the source first, then replace `backlog:intake` with `backlog:triaged`. Verify the final labels and closed status.

Before creating a child, check the source links and look for a child already linked back to the source with the planned title and context. Reuse a matching issue when resuming. If a creation is uncertain, reread the source and look for the original child before trying another write. If a match is ambiguous, stop and report the uncertainty. If the source changes during a split, leave it open and review the existing children before continuing.
