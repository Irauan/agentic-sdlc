# Evals

Every skill is built and changed through evals. They live in this repository and do not ship with the plugin.

## Tool

[`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals.md), following [principle 3](principles.md#3-opinionated-grounded-in-the-market). Cases live in `evals/` at the repository root, the tool's default, with one folder per skill or subagent and one folder per case inside it:

```
evals/
├── <skill-or-subagent>/
│   └── <case>/
│       ├── prompt.md           the input, with run settings in frontmatter
│       ├── case.yaml           optional: transcript to replay, fixtures
│       ├── graders/<name>.md   one grader per file: the expected result and how it is judged
│       └── <fixtures>          files the case needs
└── results/                    written by each run, not committed
```

For example, `evals/spec/password-reset/prompt.md`. Every case is tagged with the name of its skill or subagent, so a skill's or subagent's cases are selected with `--tag`. Every run starts in an empty workspace that loads only the plugin under test.

Granting `Bash` to a case needs the OS sandbox: on Linux, `bubblewrap` and `socat`. Without them the run is refused. A `Bash(echo *)` grant does not cover commands that expand variables, so grant the exact command, such as `Bash(printenv *)`.

## Writing a case

- **Eval first**: a case is written before its skill exists. Its first run, without the skill, is the baseline: the failing test of a TDD cycle. Once the skill exists, the same case runs again, and the comparison shows whether the skill helps.
- **Deterministic checks first**: text patterns in the answer, the transcript or a file; whether a tool was used or not; tool order; whether a file exists.
- **A judge with a rubric** only for what is qualitative, such as "the spec is clear".
- **Conversations**: a case for a conversational skill copies a real session transcript, as Claude Code records it under `~/.claude/projects/`, into the case folder and points `context.history_file` at it. The case prompt becomes the next user turn. The transcript stops before the skill is called, so the baseline is not contaminated, and both arms use the same transcript.
- Real decisions, errors and fixes from projects become cases ([principle 8](principles.md#8-the-harness-learns-from-its-user)).

## What is compared

| When | Arms | Question |
|---|---|---|
| A new skill | without the skill × with it | does the skill help? |
| A change to a skill | previous version × new version | did the change help, and at what cost? |
| Periodically | without the skill × with it | is the skill still needed, for example after a new model? |

With `--ablation with-without`, a case with `context.history_file` runs both arms, each resuming the same conversation, so the comparisons without and with the skill hold for conversations too.

## How much

- **5 runs per case and per arm, always**, so every comparison is the same.
- **At least 10 cases per skill**, which gives 50 trials per arm, enough to see differences of about 20 percentage points. Smaller differences need more cases, not more runs.

## Cost

There is no budget in money: the fixed number of runs bounds the cost, and cost becomes a measured result. Measure cost per completed task, not per request.

A new version that costs more than 1.5 times the previous one per completed task goes in only if its quality gain justifies it, and the reason is recorded. The limit can be adjusted with use.

## Model and effort

The model and effort pair of each skill or subagent is found by evals too, with the same cases and 5 runs per case for each pair tried. Instead of a blind grid, a search starts from Anthropic's recommendation for the situation of the work and moves only as far as the results require.

### The target

A skill or subagent passes when its pair succeeds in at least **90%** of its trials. With 50 trials, a measured 90% means the true rate is very likely between about 79% and 96%, so even the worst plausible case succeeds about 4 times in 5. More cases narrow that band. It can lower its target when its eval shows 90% is unrealistic, and the reason is recorded.

### The search

The search never starts at the bottom. It starts at the [starting point](models.md#starting-points) of the work's situation, the pair Anthropic recommends for it, and moves one step at a time:

1. **Start** at that starting point.
2. **Below the target**: never go down. Go one effort level up on the same model. If that reaches the target, keep it and go to step 3: no stronger model is tried. If it still misses, move to the next stronger model at its recommended start: Sonnet `medium`, Opus `medium`, then Fable `high`.
3. **At or above the target**: step down one effort level, or, below `low`, to the next cheaper model at `high`. Keep the cheaper pair while it stays at or above the target and within 5 points of the previous one. Stop at the first step that fails either test, and keep the pair before it. This holds for Fable too: if Fable `medium` or `low` reaches the target, it costs less than `high`.
4. **If no Fable level reaches the target**, the model is not the problem: the skill or the task needs work.

For example, the build starts at Sonnet `medium`. At 70%, it skips Sonnet `low` and tries Sonnet `high`. With little gain, it moves to Opus `medium`, which passes. Opus `low` then drops, so Opus `medium` stays.

### Comparing two pairs

Two pairs are compared only when both reach the target; a pair below it simply loses. Differences up to **5 points** count as noise, and the cheaper pair per completed task wins. Cost per completed task is the total cost divided by the tasks that succeeded. For example, a pair at 90% for half the cost of one at 93% wins.

A difference above 5 points that the trials cannot confirm, since they detect only about 20, is inconclusive: rerun that comparison with more cases until the difference is confirmed or disappears, before keeping the more expensive pair. The tolerance can be adjusted with use, and lowered for stages where a failure interrupts the engineer.

### Running it

The search runs when a stage is created and periodically, not on every change, since every pair tried multiplies the cost of an eval. [`evals/runner.py`](../../evals/runner.py) runs it as a thin layer over `claude plugin eval`: it pins the model with `--model` and the effort with the `CLAUDE_CODE_EFFORT_LEVEL` environment variable, which overrides the effort of the session and of every subagent. A subagent's `model` field cannot be overridden that way, so skills and subagents declare neither. It reads each run's `passed` and the suite's `costUsd` from the `--json` output, where every run's score, cost, turns and duration also are, and writes the table of pairs it tried, with `search.json` and each pair's raw result, under `evals/results/`. A difference counts as confirmed when a two-sided Fisher exact test on the two success counts gives p < 0.05.

## When evals run

When a skill changes, not on every commit.

## Known gaps, to confirm in practice

- **Locked tests**: there is no direct check that a file was not modified. The closest is asserting that no `Edit` or `Write` call touched the test paths.
- **No code graders**: for end-to-end checks, the agent writes the command's outcome to a file, which a pattern then checks.
