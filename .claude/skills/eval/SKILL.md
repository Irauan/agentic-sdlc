---
name: eval
description: Run this repository's eval cases for one skill or subagent with `claude plugin eval`, the same way every time, and summarize the result. Use to take a new skill's baseline, to measure a skill after a change, or before a model and effort search.
argument-hint: <skill> [baseline]
disable-model-invocation: true
---

# Eval

Runs the eval cases of one skill or subagent of this repository. The method is [docs/foundation/evals.md](../../../docs/foundation/evals.md): read it first. This skill belongs to the repository and does not ship with the plugin. It has no eval case of its own: its deterministic steps live in [evals/summary.py](../../../evals/summary.py), covered by `evals/test_summary.py`.

The argument names the skill, which is also the tag of its cases in `evals/<skill>/`. Run every command from the repository root.

## Before running

1. **Cases.** Confirm `evals/<skill>/` has at least 10 cases and every `prompt.md` has `runs: 5` and `tags: [<skill>]`. If not, say what is missing and stop.
2. **Free passes.** Read every grader. A negative grader, such as `max: 0`, `exists: false` or `not_contains`, passes when the agent does nothing, so check it fails when the unwanted thing happens anywhere, not only in the expected place. A check that no spec was written looked only at `.ai/work/` and passed while the baseline wrote `SPEC.md` elsewhere; it became `tool_used: Write` with `min: 0`, `max: 0`, `arm: both`.
3. **Competing skills.** Check that no other plugin skill can answer the cases' prompts on its own. Every skill that should not fire needs `disable-model-invocation: true` in its frontmatter.
4. **Which run.** Look for the stored baseline, `evals/results/<skill>-baseline.json`.
   - None, or the argument says `baseline` (periodically, such as after a new model): run both arms, `--ablation with-without`.
   - Otherwise: run only the plugin arm, `--ablation none`, and compare it with the stored baseline. Never rerun the baseline to measure a change.

Show the command, the number of runs (cases × 5 × arms), and the cost of the stored baseline as a guide, and wait for the user's go-ahead: a run costs real money.

## Running

```
claude plugin eval . --tag <skill> --ablation <with-without|none> --no-publish --trust-plugin -j 4 --json evals/results/<skill>-<label>.json
```

- `<label>` is `baseline`, or for a measure `with-` plus the date and time, such as `with-20261220T1600`.
- Add `--allow-tools Write` when the cases write files: a case's `allowed_tools` cannot grant `Write`. Grant `Edit`, `Bash` or others the same way only when the cases need them; `Bash` needs the OS sandbox (evals.md, "Tool").
- **Never pass `--max-cost-usd`.** The fixed number of runs bounds the cost, and cost is a measured result (evals.md, "Cost").
- Runs take minutes: run the command in the background. Exit 1 only means a case scored below the threshold; the JSON still holds every run.
- Never rerun an arm that already finished to fix a grader: fix the grader, then measure again with the next run.

## Summary

```
python evals/summary.py evals/results/<skill>-<label>.json --skill <skill> [--baseline evals/results/<skill>-baseline.json]
```

Pass `--baseline` for a plugin-arm-only run. Show the user the output, which has:

- per case, the passed runs out of 5 in each arm, and the totals;
- per grader, the pass count in each arm;
- the total cost, and the baseline's;
- **graders that pass every baseline run**: for each, explain whether it is vacuous, by step 2 above, or really something the baseline already does; a vacuous one is fixed before the result counts;
- **plugin-arm runs that did not call the skill**: another skill fired, no skill did, or there was no judge evidence to check. When another plugin skill fired, the result does not measure this skill: say which, and fix the competing skill before the next run.

Then compare with the target, 90% of the trials (evals.md, "The target"), and the cost per completed task with the previous measure: a new version that costs more than 1.5 times as much needs a quality gain that justifies it, and its reason recorded.

## After the target

Only once the skill reaches the target, search for its model and effort pair with [evals/runner.py](../../../evals/runner.py) (evals.md, "Running it"). Never search before: a skill below the target is fixed first.
