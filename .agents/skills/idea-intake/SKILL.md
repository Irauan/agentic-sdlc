---
name: idea-intake
description: Turn raw software development ideas, including dictated notes and mixed topics, into a single GitHub issue draft. Show the user your understanding and the draft before publishing. Also use to release an existing draft intake for triage.
---

# Idea Intake

Follow [docs/github-issues.md](../../../docs/github-issues.md) for the repository, tools, labels, and writes. If the user only asks to release an existing draft intake, follow Release an intake there.

## Draft the issue

Write a concise title and a single issue body in the language of the user's notes unless they request another language. Summarize the ideas in your own words. Remove speech fillers, false starts, accidental repetition, and remarks about the conversation or about running the intake itself. Preserve distinct ideas, concrete details, links, constraints, and open questions. Keep uncertainty visible and leave related or unrelated ideas from the same intake together in the draft.

## Review with the user

Show the target repository, exact proposed title, full proposed body, and proposed labels. Every new intake issue is created with `lane:backlog` and `backlog:draft`. Approval of the draft authorizes publication in that state. Releasing the issue for triage is a separate, explicit operation. The draft should show what you understood. Ask whether it reflects their intent and whether to publish it. Wait for explicit approval of that draft before creating the issue, even if the initial request asked you to record the ideas. If the user requests edits or changes the destination, show the updated draft and obtain approval for that version.

## Publish and verify

After approval, confirm the approved labels exist or can be created before publishing. Create one issue using the approved repository, title, and body with `lane:backlog` and `backlog:draft`.

Re-read the issue using the returned reference. Verify its repository, title, body, and approved labels against the draft, allowing only line-ending normalization for the body. Verify that the published issue has `backlog:draft` as its sole `backlog:` label. Return the issue link and say whether verification passed.

## Offer to release the issue for triage

After verifying publication, show the issue link and ask as the final question whether the user wants to release the issue for triage now or leave it as a draft. If the `backlog:intake` label needs to be created, mention that in the question. Wait for a separate, explicit choice, then follow Release an intake.
