# Evals

Every skill is built and changed through evals. They live in this repository and do not ship with the plugin.

## Tool

[`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals.md), following [principle 3](principles.md#3-opinionated-grounded-in-the-market). Each case is a folder under `evals/` with a `prompt.md` (the input) and `graders/` (the expected result and how it is judged). Every run starts in an empty workspace that loads only the plugin under test.

## Writing a case

- **Deterministic checks first**: text patterns in the answer, the transcript or a file; whether a tool was used or not; tool order; whether a file exists.
- **A judge with a rubric** only for what is qualitative, such as "the spec is clear".
- Real decisions, errors and fixes from projects become cases ([principle 8](principles.md#8-the-harness-learns-from-its-user)).

## What is compared

| When | Arms | Question |
|---|---|---|
| A new skill | without the skill × with it | does the skill help? |
| A change to a skill | previous version × new version | did the change help, and at what cost? |
| Periodically | without the skill × with it | is the skill still needed, for example after a new model? |

## How much

- **5 runs per case and per arm, always**, so every comparison is the same.
- **At least 10 cases per skill**, which gives 50 trials per arm, enough to see differences of about 20 percentage points. Smaller differences need more cases, not more runs.

## Cost

There is no budget in money: the fixed number of runs bounds the cost, and cost becomes a measured result. Measure cost per completed task, not per request.

A new version that costs more than 1.5 times the previous one per completed task goes in only if its quality gain justifies it, and the reason is recorded. The limit can be adjusted with use.

## Model and effort

Each stage's model and effort are found by evals too: the same cases run 5 times for each model and effort pair, and the best pair becomes that stage's baseline. Choose in two steps:

1. **Quality first**: keep only the pairs whose success rate is within **5 points** of the best one. Differences up to 5 points count as noise.
2. **Then the cheapest**: among those, take the pair with the lowest cost per completed task, which is the total cost divided by the tasks that succeeded.

For example, if three pairs succeed 95% of the time and one runs at `medium` effort while another runs at `high` for twice the cost, the `medium` pair wins. A pair at 90% for half the cost of one at 93% wins too.

A difference above 5 points that the trials cannot confirm, since they detect only about 20, is inconclusive: rerun that comparison with more cases until the difference is confirmed or disappears, before paying for a stronger model or effort. The 5-point tolerance can be adjusted with use, and lowered for stages where a failure interrupts the engineer. The candidate grid is in [Models](models.md#choosing-model-and-effort). A grid multiplies the cost of an eval, so it runs when a stage is created and periodically, not on every change.

## When evals run

When a skill changes, not on every commit.

## Known gaps, to confirm in practice

- **Conversations**: each case is a single prompt. Conversational skills, such as onboard and spec, replay a recorded transcript.
- **Locked tests**: there is no direct check that a file was not modified. The closest is asserting that no `Edit` or `Write` call touched the test paths.
- **Variance**: the report gives each run's score but not the spread; compute it from the JSON output when needed.
- **No code graders**: for end-to-end checks, the agent writes the command's outcome to a file, which a pattern then checks.
- **Effort per case**: eval cases have no effort field, there is no `--effort` flag, and case `env` keys must start with `EVAL_`. Pin the model with `--model` and vary effort through the `effort` field of the skill or subagent under test, one variant per level.
