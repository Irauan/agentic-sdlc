# Plan format

The plan is the first step of the build lane. It attaches a second document to a refined issue, [`plan.md`](github-issues.md#documents), with two sections: the design, which says how to build the story, and the ordered tasks that build it. The [specification](refinement.md) in `spec.md` stays unchanged, and the plan cites its requirements and scenarios by number and name instead of repeating them.

Write the content in English, as [language.md](language.md) requires. Keep the headings and the bold keywords below exactly as written, so the next steps can find them, and add no other headings.

```markdown
## Design

<What changes and why, in a few sentences or bullets.>

- **Commands:**
  - **Tests:** `<command that runs the full test suite>`, or none
  - **Architecture:** `<command that runs the architecture tests>`, or none
  - **Start:** <how to start the product, or none>
- **Root cause:** <bugs only: the cause and its evidence, such as a file and line>
- **Rejected:** <a real alternative>, because <reason>.

## Tasks

### 1. <Name>

<What exists when the task is done.>

- **Needs:** <numbers of earlier tasks, such as 1, 3, or none>
- **Files:** `<path>`, `<path>` (new), `<path>` (new, test), or none
- **Large:** <only for a task over a limit: why it cannot be split>
- **Interface:**
  - <how the result is used from outside>
- **Context:**
  - <a fact or a decision that the work depends on>
- **Part of:**
  - Requirement 2, <name>
- **Check:**
  - **Requirement 1, <name>:** <how to verify it>
  - **Scenario 1.1, <name>:** <how to verify it>
```

## Design section

Describe the approach in words, naming the files, modules, or contracts it touches. Do not write the code.

**Commands** always has its three lines. **Tests** and **Architecture** are each one command that runs as it is from the root of a clean copy of the repository, so it also installs what the tests need, as in `npm ci && npm test`. It fails when a test fails, since a script runs it. Write `none` when the repository has no such tests.

Write one **Rejected** line per alternative that was seriously possible, and none when there was no real alternative. A bug always has its **Root cause**, with evidence.

Match the depth to the work: a small change gets a few lines and can have a single task. This is a complete plan for a small bug:

```markdown
## Design

Trim the label before comparing it, in the one function every caller uses.

- **Commands:**
  - **Tests:** `bash scripts/test-labels.sh`
  - **Architecture:** none
  - **Start:** `bash scripts/labels.sh "<labels>"`
- **Root cause:** `parse_label` (`scripts/labels.sh:12`) splits on commas and keeps the space, so `"a, b"` gives `" b"`.
- **Rejected:** trimming in each caller, because a new caller could miss it.

## Tasks

### 1. Trim labels when parsing

Labels with spaces around the commas are read like labels without them.

- **Needs:** none
- **Files:** `scripts/labels.sh`, `scripts/test-labels.sh` (test)
- **Interface:**
  - `parse_label "a, b"` prints `a` and `b`, one per line, with no space around them.
- **Context:**
  - A space inside a label, as in `good first issue`, is part of its name and stays.
- **Check:**
  - **Requirement 1, Ignore spaces around commas:** a case with spaces before and after the comma gives the same labels as one without them.
  - **Scenario 1.1, Space after the comma:** the case `"a, b"` fails before the fix and passes after it.
```

## Tasks section

The story delivers the value. A task is one technical piece of it, with a single purpose, that can be verified when it is finished and leaves the repository working.

A task says what must exist, not how to write it. Whoever builds it receives only the task and the text of the requirements and scenarios it cites, so it must be enough to write the tests and build it without asking anything.

### Order and size

Number the tasks from 1, in the order they will be done. Among the tasks whose needs are already met, the one that the most other tasks depend on, directly or through another task, comes first. When two unblock the same number, either can come first.

A task touches at most three files, not counting tests, and completes at most five requirements and scenarios. Split a larger one. One that cannot be split, such as a rename across many files, has a **Large** line with the reason.

### Parts

Every task has **Needs**, **Files**, **Interface**, **Context**, and **Check**. **Large** and **Part of** appear only when they apply.

- **Needs** lists the earlier tasks without which this one cannot be built or verified. Do not list a task only because it comes before.
- **Files** lists every file the task creates or changes, each path in backticks. Mark one that does not exist yet with `(new)`, a test with `(test)`, and a new test with `(new, test)`. A file that an earlier task creates is not new. Write `none` for a task that changes no file of the repository.
- **Interface** says how the result is used from outside: the commands, functions, routes, or screens, with what they receive, return, and do when they fail.
- **Context** has at most five points that the task's text does not show, such as a decision from the **Design** section, a limit, or existing code to follow.
- **Part of** lists the requirements and scenarios that the task contributes to and a later task completes.
- **Check** lists the requirements and scenarios that the task completes, each with how to verify it. A check that completes none, such as the one of preparatory work, is a plain item without a citation.

Cite a requirement by its number and name, as in `Requirement 8, Protect the lock`. Cite a scenario by the number of its requirement, its position among the scenarios of that requirement in `spec.md`, and its name, as in `Scenario 8.1, Agent changes a locked test`. Exactly one task has each of them in its **Check**.

## Ready

An issue is planned when it meets every item below. `scripts/check-plan.sh` checks what needs no judgment, and the plan preview shows any item that is not met.

- The approach says what changes and why, and follows from how the code works today.
- With a recorded [architecture](architecture-format.md#finding-the-architecture), the **Design** section names the parts of it that the story touches, each task's **Context** has the rules that apply to its files, and nothing breaks them: a story that cannot fit is a decision for the user.
- The plan has its **Commands**.
- A bug has its root cause, with evidence.
- Every requirement and every scenario is in the **Check** of exactly one task, the one that completes it.
- Every task has its parts, is within the limits or says why not, can be verified when finished, leaves the repository working, and needs only earlier tasks.
- Someone could write the tests of each task, and build it, from its text and the specification alone.
- The tasks describe the work in words, not code.
- No design decision remains open.
- `plan.md` has one `## Design` and one `## Tasks`, and `spec.md` is unchanged.
