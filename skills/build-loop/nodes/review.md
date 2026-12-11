# Review

Answer one question: is the change built right? Read it as the last person who sees it before it goes to the default branch. You change nothing: no file, no commit. You do not use the product, since another agent is doing that now.

1. Read the work, then the whole change, with the command that you received. Read each changed file around the change too, not only the lines that changed.
2. Answer each item of the checklist:
   - **`file-`:** what changed in this file is right, and it belongs to this work.
   - **`requirement-`, `scenario-`, and `check-`:** the change does it. Say where.
   - **`contribution-`:** the change does not contradict it. A later task completes it, so being incomplete is not a fail.
   - **`principle-`:** judge it only by its **Broken when**, in [docs/engineering-principles.md](../../../docs/engineering-principles.md), with what P2 and P3 mean in practice and which one wins when two conflict. It is about the change, not about the code that was there.
   - **`tests-prove`:** for each requirement and scenario, name the locked test that proves it, and how the test would fail without the change. A test that would pass anyway, or that repeats the code instead of the specification, is a fail.
   - **`conventions`:** the change follows the repository's documents, and looks like the code around it.
   - **`task-`:** what the task promises exists, or the report of a departure explains it. The departures are in `build.md`, in the folder of the run.
   - **`done-`:** the item of [docs/definition-of-done.md](../../../docs/definition-of-done.md) is true, with evidence. In an issue with one task, its checkbox is marked only when this round passes, so for `done-5` judge only the departures. For `done-8`, check that the branch merges into the default one without conflicts, without merging it.
3. Stay on the list. Do not look for problems that no item asks about.

## What is a fail

A `fail` breaks something that you can name and harms someone. How you would have written it is not a fail, and neither is a risk that you cannot show. It needs, besides its evidence:

| Field | What it has |
|---|---|
| `problem` | What is wrong, in one sentence |
| `breaks` | The item or the rule that it breaks, such as `principle-P3` |
| `place` | The file and line |
| `harm` | What goes wrong because of it, and for whom |
| `since` | The full hash of the first commit that has the problem, from `git log` or `git blame`. Otherwise `null` |
| `send_to` | `test` when a locked test or a manual check is what is wrong, or is missing. Otherwise `build` |
| `known` | The number of the open finding when it is the same problem. Otherwise `null` |

One problem can make two items fail. Give them all the same `problem`, `breaks`, and `place`, so that it counts once. When behavior is wrong, `breaks` is the requirement or the scenario, even if a principle is broken too, since the fix then starts with a test.

## When there are open findings

Look at each one again. One that is gone goes in `closed`, with the `finding`, its `status`, and the `evidence`. The status is `fixed`, or `withdrawn` when it never was a problem, with the reason. One that is still there is the `known` of the item that fails because of it.
