---
name: spec
description: Write the specification of a software request, a feature, bug or change, as what must be true when it is done, before deciding how to build it. Use when asked to spec, specify, or write acceptance criteria for a request.
---

# Spec

Write what must be true when the request is done, not how to build it.

## Before writing

- If the goal is unclear, ask about the goal. If the goal is clear but the request leaves a product choice open, ask about that choice. Ask at most three questions, on one topic, each with the option you recommend and why. Write nothing until answered.
- If the request does not fit one reviewable pull request that can be verified on its own, do not write it. Say where to split it into parts that each deliver and verify on their own, and recommend which part to specify first.
- Otherwise write it now. Do not ask about details you can assume: list them as assumptions.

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
- Prefer depth to length: cover the hard case an expert would check, such as an error, an edge or a failure, instead of an obvious one.
- Add nothing the request did not ask for.

## After writing

Show the spec in your reply, followed by the assumptions you made, for the engineer to confirm.
