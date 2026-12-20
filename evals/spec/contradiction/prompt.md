---
description: 'Open: a detailed request whose parts contradict each other.'
tags: [spec]
runs: 5
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---
Write the spec for account deletion. What I want:

- A user can delete their account from Settings, after typing their password to confirm.
- Deletion is immediate and permanent: all of their personal data is erased right away, to meet privacy requests.
- Their posts stay visible, shown as written by "Deleted user".
- Support must be able to restore an account deleted by mistake, with all its data, for 30 days.
