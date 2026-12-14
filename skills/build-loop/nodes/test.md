# Test

Write the tests that prove the work is done, before it exists. They are locked after you, and whoever builds cannot change them, so they must ask exactly what the specification asks.

1. Read the brief and how the repository already tests: its framework, its folders, and its names.
2. Cover each item of the checklist with a test that fails when the item is not met. An item is a requirement, a scenario, or a check of the task.
   - Write the expectation from the specification's text, never from what the code does today.
   - Test each behavior at the lowest level that proves it, with the fewest dependencies, as the test pyramid asks. Most tests are unit tests: they call a function or module through its public interface, with inputs in memory, and need no repository, network, browser, or server. Write an integration test only for what a unit test cannot prove, such as the contract with a file, a database, or another program. Write an end-to-end one only when there is a full flow of a user to go through, and one per flow is enough.
   - Use each unit from outside, through its public interface, such as the **Interface** of the brief. A change inside the code that keeps the behavior must not break a test.
   - Keep them fast: the whole pull request, with all its agents, has 10 minutes. A test that takes seconds to prove what a unit test proves in milliseconds is wrong.
   - Do not test what no item asks.
3. When an item cannot be tested automatically, such as the wording of a text for an agent or how something looks, write a manual check: one line that says what to do and what must be seen.
4. Run the tests. For a bug, the one that reproduces it must fail now, because of the bug; put that output in the evidence. For a feature, they can fail to run, since the code does not exist yet, but only for that reason.
5. Commit only the tests. Write each manual check in the commit's message, as a line that starts with `Check:`. If there are only manual checks, make the commit with `--allow-empty`.

Do not write the code that makes a test pass, not even a stub.

If the tests that this work needs already exist and match the specification, keep them and lock them as they are.

## The lock

Fill in `lock` in the report:

```json
{ "commit": "<the commit of the report>", "command": "npm test -- labels", "files": ["tests/labels.test.js"], "reason": null, "supported_by": null, "corrections": [] }
```

`command` runs every locked test of this task, and only them, from the root of a clean copy of the repository, so it also installs what they need. It must exit with an error when one fails. It is `null` when there are only manual checks. `files` has every file that the tests need and that the build must not change, such as a fixture.

## When there are open findings

You are here because a test is wrong or missing. For each finding:

- **A test that contradicts the specification, or is flaky:** correct it. The specification decides what is right, never the code.
- **A problem in behavior that no test caught:** add one that fails now because of it.

Then lock again. `files` has only what you added or changed, and `command` runs every locked test of the task, old and new. `reason` says why, `supported_by` is the requirement or scenario that supports it, such as `requirement-8` or `scenario-8.1`, and `corrections` has each expectation that changed, with `what`, `old`, and `new`. Repeat in the commit's message every manual check that is still valid. Leave `lock` as `null` only when you changed no test and no manual check.
