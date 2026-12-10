# Design format

Design attaches a second document to a refined issue, [`design.md`](github-issues.md#documents), with two sections: how to build the story, and the ordered tasks that build it. The [specification](refinement.md) in `spec.md` stays unchanged, and the design cites its requirements by number instead of repeating them.

Write the content in English, as [language.md](language.md) requires. Keep the headings and the bold keywords below exactly as written, so the next steps can find them, and add no other headings.

```markdown
## Design

<What changes and why, in a few sentences or bullets.>

- **Root cause:** <bugs only: the cause and its evidence, such as a file and line>
- **Rejected:** <a real alternative>, because <reason>.

## Tasks

1. **<Name>.** <What it delivers.>
   - **Check 1, 2:** <how to verify those requirements>
   - **Check <scenario name> (2):** <how to verify that scenario>
2. **<Name>.** <What it delivers.> Needs 1.
   - **Check 3:** <how to verify it>
```

## Design section

Describe the approach in words, naming the files, modules, or contracts it touches. Do not write the code.

Write one **Rejected** line per alternative that was seriously possible, and none when there was no real alternative. A bug always has its **Root cause**, with evidence.

Match the depth to the work: a small change gets a few lines and can have a single task. This is a complete design for a small bug:

```markdown
## Design

Trim the label before comparing it, in the one function every caller uses.

- **Root cause:** `parse_label` (`scripts/labels.sh:12`) splits on commas and keeps the space, so `"a, b"` gives `" b"`.
- **Rejected:** trimming in each caller, because a new caller could miss it.

## Tasks

1. **Trim labels when parsing.** `parse_label` accepts spaces around commas.
   - **Check 1, Space after the comma (1):** a new case in `scripts/test-labels.sh` fails before the fix and passes after it.
```

## Tasks section

Number the tasks from 1, in the order they will be done. Each one can be verified when it is finished and leaves the repository working. Where the work allows it, make a task a thin end-to-end part of the behavior instead of one technical layer.

- **Needs** ends the task's text with the numbers of the earlier tasks it depends on. A task without it depends on none.
- **Check** says how to verify the requirements, by number, and the scenarios, by name and number as in the specification, that the task completes. When several tasks deliver a requirement, cite it in the one that completes it.
- A task that completes no requirement, such as preparatory work, has a plain `- **Check:**` line.

## Ready

An issue is designed when it meets every item below. No script checks this: the design preview shows any item that is not met.

- The approach says what changes and why, and follows from how the code works today.
- A bug has its root cause, with evidence.
- Every requirement and every scenario is in a **Check** of the task that completes it.
- Every task can be verified when finished, leaves the repository working, and needs only earlier tasks.
- The tasks describe the work in words, not code.
- No design decision remains open.
- `design.md` has one `## Design` and one `## Tasks`, and `spec.md` is unchanged.
