# Engineering principles

These principles remind the agents of what they already know, instead of teaching it. [Build plan](../skills/build-plan/SKILL.md) and the nodes of the build loop follow the ones that name them.

| # | Principle | Broken when | Used by |
|---|-----------|-------------|---------|
| P1 | Follow the repository's architecture | The change ignores the recorded architecture or, without one, the layers, patterns, or reusable code of the existing code | Plan, test, build |
| P2 | Single responsibility (SRP), always | A file has logic its name does not promise, or its own logic is scattered elsewhere | Plan, test, build, review |
| P3 | Domain logic in the domain, always | A business rule sits in a handler, provider, or `Helpers`/`Utils` file, or a value with rules is passed around as a plain string or number | Plan, build, review |
| P4 | Simplest solution (KISS, YAGNI) | It adds something the specification does not need | Plan, test, build, review |
| P5 | The rest of SOLID, where it solves a real problem | A change breaks code that relies on a contract, or an abstraction has no use | Plan, build, review |
| P6 | One source of truth (DRY) | The same rule lives in two places | Plan, build, review |
| P7 | The rest of domain-driven design (DDD), when the domain is complex | `plan.md` calls for a pattern and the change skips it, or the change adds one the plan did not call for | Plan, build, review |
| P8 | Least privilege | Code, tokens, or users get more access than they need | Plan, build, review |
| P9 | Validate at trust boundaries | Outside input is used unchecked, or secrets leak into code or logs | Plan, build, review |
| P10 | Fail visibly | An error is swallowed or hidden | Build, review |
| P11 | Test behavior, at the lowest level that proves it | A refactor that changes no behavior breaks a test, a requirement has no test that proves it, or a test needs a repository, network, browser, or server when a unit test would prove the same | Test, build, review |

Scripts read this table, so each principle stays on one line, and its number never changes or is used again.

## When two principles conflict

The one higher on the list wins, with one exception: in new code, P2 and P3 win over P1, so a repository that already has a `Utils` folder does not gain more of it. Existing files stay as they are unless the story is about them.

## What P2 and P3 mean in practice

- A file has one responsibility and holds all of its logic: opening a handler shows all the logic of that handler, and only that.
- No file is named `Helpers`, `Utils`, `Common`, or `Manager`. Each is named after the concept or job it holds.
- A business rule lives with the data it is about, even when only one handler uses it. The handler coordinates and does not decide.
- A value with its own rules, such as an email or an amount of money, is a value object. A value with no rule stays plain.
- Names use the words of the business, the same as in the specification.
- Technical logic, such as retrying a request, has its own well-named file outside the domain.
- In code without classes, the same rules apply to modules and functions.

## Adding a principle

The list grows only when the same problem shows up in reviews more than once. What a linter can check stays in the linter.
