# Pipeline

```
onboard          once per project: understand it, set up what it needs
  -> spec        verifiable acceptance criteria, or where to split a request too big
  -> plan        only when the change needs one, including how each criterion is verified
  -> build loop  at most ten rounds, orchestrated by the session that starts it
       1. test agent     writes tests from the plan only; tests are then locked
       2. build agent    implements until the tests pass, running them itself
       3. verify agent   runs 1 to 3 end-to-end checks of the behavior
  -> regression  only the tests affected by the change, run locally
  -> pull request + code review
  -> ship        automatic by default, can be turned off per project
  -> retrospective
  -> monitoring  optional, per project
```

## Spec and breakdown

The spec states what must be true, as acceptance criteria that can be checked: "returns 404 for an unknown id", not "works well". A request that does not fit one reviewable pull request is split by the breakdown, which starts inside the spec skill. Its format, size test and eval are in [Spec](spec.md).

## Plan

A change of one or two files with an obvious approach goes to the build without a plan. Otherwise one plan per spec, as small tasks in concrete steps. It also says how each criterion is verified: an automated test, a command, or a described manual step. The plan is the contract: the build follows it and does not plan again. If the plan is wrong, the build stops and the plan is corrected instead of departed from. Whether the build loads and follows the plan is measured in evals. Since the test agent only implements tests, every acceptance criterion needs a concrete test case in the plan, and the plan's eval checks that it has one.

## Build loop

Three separate agents, each with its own context: the one that tests does not know how the code will be written, and the one that verifies did not build it. The session that starts the loop orchestrates them, as [Orchestration](orchestration.md) describes.

- **Locked tests.** A hook keeps the build agent from editing test files, and a check compares the tests with the version the test agent delivered.
- **A wrong test.** The build agent cannot change it. It returns the task to the test agent with its reason. If the impasse persists, the loop is stuck.
- **Verify** checks behavior by running the system, never by reading the code and comparing it with the spec. Its end-to-end checks are written from the spec, before the build, by an agent that does not build, and are locked as well. Verification takes at most five minutes, and faster is better.
- **Rounds** count every return to any stage, up to ten. The stop conditions are in [principle 4](principles.md#4-autonomy-by-default).

## Regression

Only what changed or is affected runs, found through the dependency graph (test impact analysis). Architecture chooses an existing tool for the stack, such as `nx affected`, `jest --findRelatedTests`, `pytest-testmon` or Bazel; any script is a thin wrapper around it. It runs locally and deterministically, with no model or CI watching it, to save CI cost and keep pull requests fast. The full suite runs periodically, outside the path of tasks, to catch what the graph misses.

## Pull request and code review

Code review comes after the pull request opens, outside the loop. Verify checks that what was built is what was asked; code review checks that it was built well.

## Ship

Release, GitHub Actions or whatever the project adopts. Automatic by default, under the exception in [principle 4](principles.md#4-autonomy-by-default).

## Memory

Every stage writes to and reads from the project's memory in `.ai/memory/`, whose contract is the [memory template](../../templates/memory.md). A hook keeps the raw transcript of every session at the end of each turn. After the spec, a subagent reads that transcript and records each decision in `semantic/decisions/`, so the plan and later stages consult what was agreed without the spec growing; the engineer confirms a single summary instead of each decision. Recording decisions is model behavior, so it comes with the spec, under eval.

## Retrospective

Reads the record of decisions, errors and fixes from the memory, and applies [principle 8](principles.md#8-the-harness-learns-from-its-user). It also writes the session notes of the memory's episodic level.

## Monitoring

Optional, since not every project has it. It watches what was delivered and opens issues, such as bugs, from the project's observability.
