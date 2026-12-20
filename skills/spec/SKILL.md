---
name: spec
description: Write the specification of a software request, a feature, bug or change, as what must be true when it is done, before deciding how to build it. Use when asked to spec, specify, or write acceptance criteria for a request.
---

# Spec

The spec fences what will be built: what must be true when the request is done, not how to build it.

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

- Criteria say what, not how: no storage, files, endpoints, libraries or code.
- Criteria cover only the behavior the request asks for, including how each step of it fails and what a failure must not reveal or change. Anything that happens in addition is an idea, even when it is common practice for this kind of feature, such as a cap on repeated use, a notification, logging, or an effect on other parts of the product: never put it in the criteria; mention it after the spec.
- Settle the values, formats and failure behavior of the requested behavior as the market usually does, and do not ask about them.

## After writing

Show the spec in your reply. After it, list in your reply, not in the file, under "Assumptions" every choice you made that the request did not give. An assumption only fixes a value, format or failure behavior of what was asked; it never adds a step or decides how the system is built. Ask the engineer to confirm or correct the spec and its assumptions. Planning starts only after they confirm.
