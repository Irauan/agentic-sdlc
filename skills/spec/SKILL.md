---
name: spec
description: Write the specification of a software request, a feature, bug or change, as what must be true when it is done, before deciding how to build it. Use when asked to spec, specify, or write acceptance criteria for a request.
---

# Spec

The spec fences what will be built: what must be true when the request is done, not how to build it. Work as the engineer's partner. Every decision about what is in and what is out is theirs: you never decide one alone and move on.

## Read the request

Read the request and the conversation before it. What was already discussed counts as part of the request.

## Before writing

Find what the request leaves open: a goal that is not clear, a solution it does not choose, two parts that contradict each other, a part that looks wrong or risky, or a blind spot, such as what should happen when the requested behavior fails, that changes what gets built. An answer any expert would give without asking, such as an expired link not working, is not open: it goes in the spec as a criterion.

- **Too big:** if the request does not fit one reviewable pull request that can be verified on its own, do not write a spec. Propose the order to build it in, as parts that each deliver and verify on their own, say which comes first and why, and ask the engineer to confirm. Then specify that part.
- **Open points:** if anything is open, do not write a spec yet. In a short message of prose, say what you understood, what is open, and what you would do and why, and ask the engineer to confirm or correct it. Start with the point that changes what gets built the most; leave how to build it to the plan. Never list lettered options or tag one as recommended.
- **Nothing open:** write the spec now.

Ideas the request did not ask for, even good practice such as rate limits or notifications, never go into the criteria on your own. Raise one as an open point if it would change what gets built, otherwise mention it after the spec.

## The file

Write `.ai/work/NNNN-short-title/spec.md`, where `NNNN` is the next free four-digit number in `.ai/work/` (`0001` if there is none). It has only these sections:

```
# <Title>

## Goal

At most two sentences: what changes and for whom.

## Acceptance criteria

1. One observable fact that must be true, and the evidence outside you that proves it: a command, a test, or a behavior someone can see.

## Out of scope

Only when it prevents a likely misreading.
```

- Each criterion says what, not how: no files, classes, columns, libraries or code, unless the request itself requires them.
- Prefer depth to length: cover how the requested behavior fails, such as an error, an edge or a misuse, instead of an obvious case.

## After writing

Show the spec in your reply and ask the engineer to confirm or correct it. Planning starts only after they confirm.
