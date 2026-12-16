# Models

Applies [principle 6](principles.md#6-the-right-model-and-effort-per-stage-measured).

## What the documentation says

From Anthropic's documentation for Claude Opus 5.5:

- `medium` is the default effort and the recommended starting point; test the neighboring levels.
- In Anthropic's testing, Opus 5.5 at `medium` beats Opus 5 at `high` on coding, and on several coding evals `low` comes close at much lower cost.
- Use `xhigh` and `max` only where a quality gain is measured: they think more, cost more and take longer, with returns that flatten.
- Before building a cascade of models, measure the strongest model at lower effort; one model also shares one prompt cache.
- Judge cost per completed task, not per request.

## Choosing model and effort

The choice is a pair, decided by measuring. A first grid to run:

| Stage | Candidates |
|---|---|
| build | Opus `low` / `medium`, Sonnet `medium` / `high` / `xhigh` |
| test agent | Opus `medium`, Sonnet `high` |
| verify | Sonnet `medium`, Haiku |

Measure success rate, cost per completed task and time for each cell, as [Evals](evals.md#model-and-effort) describes.

Once chosen, the pair is fixed in the frontmatter of the stage's subagent or skill, with `model` and `effort`. The `effort` field overrides the session's level, but the `CLAUDE_CODE_EFFORT_LEVEL` environment variable overrides it.

## The orchestrator instead of the advisor

Claude Code's advisor lets a model consult a stronger one at decision points, but with current models its advice comes back encrypted, so it cannot be observed, and the plugin cannot turn it on: it is the user's setting. The plugin uses an orchestrator instead, which keeps everything readable:

- The session that starts the build loop reads only the spec and the plan, breaks the work down, and starts the test, build and verify workers.
- A subagent cannot stop midway to ask. It ends with its question in its report; the orchestrator answers and resumes the same subagent, which keeps its context.
- Workers return short reports (status, problems, questions) and keep details in files. The orchestrator never reads code.
- Each worker receives only what its role needs: the test agent gets the plan, verify gets the spec, and neither gets the build's code.

The native advisor stays optional, to try if an eval shows that it helps.

## Decision brief

When the orchestrator calls the engineer, it first researches through a subagent, then delivers:

- **Decision**: what must be decided, in one sentence.
- **Why it stopped**: which trigger of [principle 4](principles.md#4-autonomy-by-default) fired.
- **What is affected**: parts of the system, users, data, contracts.
- **Recommendation**: what to do, why it is the best choice, and how costly it is to revert.

One recommendation, not a list of options: the engineer agrees or proposes another. Follow-up questions start another research subagent.
