---
description: 'Open: a long, detailed request with a blind spot.'
tags: [spec]
runs: 5
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---
Write the spec for team invitations. Here is everything I have in mind:

- An admin types one or more email addresses on the Team page and clicks Invite.
- Each person gets an email with a link. Clicking the link opens a sign-up form with the email already filled in; after signing up they land in the team's workspace.
- Invited people join with the Member role. Admins can change the role later on the Team page.
- The Team page shows pending invitations with the date they were sent, and an admin can resend or cancel one.
- A link works only once.
