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

At most two sentences: what changes, and for whom, named as the people who use it.

## Acceptance criteria

1. One observable fact that must be true, and the evidence outside you that proves it: a command, a test, or a behavior someone can see.

## Out of scope

Only when it prevents a likely misreading.
```

- Criteria say what, not how: no storage, files, endpoints, libraries or code.
- Criteria cover only the behavior the request asks for: each one traces to something the request says, or to how a requested step fails for the user (bad input, nothing to act on, something no longer valid, the step itself failing) and what that failure must not reveal. Everything else is an idea, even when it is common practice for this kind of feature, such as access rules, a cap on repeated use, a notification, a progress or double-click guard, logging, extra security hardening, or an effect on other sessions or parts of the product: never put it in the criteria; mention it after the spec.
- What the request states as fact, such as the shape of its input, is given: no criterion or assumption covers a case it rules out.
- Settle the values, formats and failure behavior of the requested behavior as the market usually does; do not ask about them or leave them open.

## After writing

Show the spec in your reply. After it, list in your reply, not in the file, under "Assumptions" every choice in the criteria that the request did not give, and nothing else. An assumption only fixes a value, format or failure behavior of what was asked; it never adds a step, moves something in or out of scope, or decides how the system is built. End your reply by asking the engineer to confirm or correct the spec and its assumptions. Planning starts only after they confirm.
