# Models

Which model and effort each stage starts from, applying [principle 6](principles.md#6-the-right-model-and-effort-per-stage-measured). The starting pair is the first step of the [search in Evals](evals.md#model-and-effort), which finds the pair each stage keeps.

## What the documentation says

From Anthropic's documentation for Claude Opus 5.5:

- `medium` is the default effort and the recommended starting point; test the neighboring levels.
- In Anthropic's testing, Opus 5.5 at `medium` beats Opus 5 at `high` on coding, and on several coding evals `low` comes close at much lower cost.
- Use `xhigh` and `max` only where a quality gain is measured: they think more, cost more and take longer, with returns that flatten.
- Before building a cascade of models, measure the strongest model at lower effort; one model also shares one prompt cache.
- Judge cost per completed task, not per request.

## Starting points

Anthropic recommends Opus as the starting point for complex, multi-step work, Sonnet for lighter, well-scoped tasks, Haiku for simple tasks, and Fable for the hardest and longest-running ones. Opus 5.5 and Haiku 5.5 start at `medium`, Sonnet 5.5 at `medium` for agentic coding, and Fable 5.2 at `high`.

| Stage | Start | Why |
|---|---|---|
| onboard, spec and breakdown, plan, architecture | Opus `medium` | thinking and decisions |
| build loop orchestrator | Opus `medium` | decides when to call the engineer |
| build, test agent | Sonnet `medium` | well-scoped coding from the plan; the test agent implements the test cases the plan already defines |
| verify | Opus `medium` | judges behavior against the spec, driving a browser or tools; a false pass is the costliest mistake |
| code review | Opus `medium` | judgment on quality |
| research and explore subagents | Haiku `medium` | read and summarize, without judging |

Skills and subagents do not declare a model or effort. A skill runs at the session's model and effort, the way an engineer runs it, so a stage's pair says which model and effort to open the session with. A worker the build loop starts runs at its own stage's pair, which the orchestrator passes when it starts it ([Orchestration](orchestration.md)); any other subagent inherits the session's.
