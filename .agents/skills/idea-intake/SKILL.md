---
name: idea-intake
description: Turn raw software development ideas, including dictated notes and mixed topics, into a single GitHub issue draft. Show the user your understanding and the draft before publishing.
---

# Idea Intake

## Draft the issue

Identify the target GitHub repository from the current working directory, which is the project where the intake runs. Resolve it with `gh repo view --json nameWithOwner`. Use another repository only if the user names one. Ask for the destination if the directory is not a Git repository, has no GitHub remote, or has several remotes (such as a fork's `origin` and `upstream`) and the context does not settle which one receives the intake.

Write a concise title and a single issue body in the language of the user's notes unless they request another language. Summarize the ideas in your own words. Remove speech fillers, false starts, accidental repetition, and remarks about the conversation or about running the intake itself. Preserve distinct ideas, concrete details, links, constraints, and open questions. Keep uncertainty visible and leave related or unrelated ideas from the same intake together in the draft.

## Review with the user

Show the target repository, exact proposed title, full proposed body, and proposed labels. Every new intake issue is created with `lane:backlog` and `backlog:draft`. Approval of the draft authorizes publication in that state. Marking the issue ready is a separate, explicit operation that replaces its `backlog:draft` label with `backlog:intake`. Labels follow [docs/labels.md](../../../docs/labels.md). Say if any proposed label needs to be created in the target repository. The draft should show what you understood. Ask whether it reflects their intent and whether to publish it. Wait for explicit approval of that draft before creating the issue, even if the initial request asked you to record the ideas. If the user requests edits or changes the destination, show the updated draft and obtain approval for that version.

## Publish and verify

After approval, reuse the approved labels or create any missing labels whose creation the user approved in the review. Confirm the labels can be applied before publishing. Create one issue using the approved repository, title, and body with `lane:backlog` and `backlog:draft`. Use GitHub's issue tools or web interface to publish and verify the issue directly.

Re-read the issue using the returned reference. Verify its repository, title, body, and approved labels against the draft, allowing only line-ending normalization for the body. Verify that the published issue has `backlog:draft` as its sole `backlog:` label. Return the issue link and say whether verification passed.

If creation returns an issue reference but the read fails, retry the read using that reference. If creation is uncertain and returns no reference, look for an issue matching the approved title, body, and timing. If you still cannot determine whether the issue was created, report that publication is unconfirmed and that another write could create a duplicate.

## Offer to release the issue for triage

After verifying publication, show the issue link and ask as the final question whether the user wants to mark the issue ready for triage now or leave it as a draft. If the `backlog:intake` label needs to be created, mention that in the question. Wait for a separate, explicit choice to mark the issue ready.

When the user chooses ready, confirm the issue is open in `lane:backlog` with `backlog:draft` as its sole `backlog:` label. Replace `backlog:draft` with `backlog:intake`, preserving the other labels. Re-read the issue and verify that `backlog:intake` is its sole `backlog:` label. Report the resulting state and the issue link.
