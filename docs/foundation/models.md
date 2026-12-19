# Models

Which model and effort to start from for each kind of work, applying [principle 6](principles.md#6-the-right-model-and-effort-for-the-work-measured). The pair follows the situation, not a fixed list of stages, so any agent that delegates work, from the build loop's orchestrator to a one-off research, picks the right pair for the task at hand. Where an eval has measured a pair for some work, through the [search in Evals](evals.md#model-and-effort), the measured pair replaces the starting one.

## What the documentation says

From Anthropic's documentation for Claude Opus 5.5:

- `medium` is the default effort and the recommended starting point; test the neighboring levels.
- In Anthropic's testing, Opus 5.5 at `medium` beats Opus 5 at `high` on coding, and on several coding evals `low` comes close at much lower cost.
- Use `xhigh` and `max` only where a quality gain is measured: they think more, cost more and take longer, with returns that flatten.
- Before building a cascade of models, measure the strongest model at lower effort; one model also shares one prompt cache.
- Judge cost per completed task, not per request.

## Starting points

Anthropic recommends Opus for complex, multi-step work, Sonnet for lighter, well-scoped tasks, Haiku for simple tasks, and Fable for the hardest and longest-running ones. Opus 5.5 and Haiku 5.5 start at `medium`, Sonnet 5.5 at `medium` for agentic coding, and Fable 5.2 at `high`.

| Situation | Start | Examples |
|---|---|---|
| Complex, multi-step work: thinking, decisions, judgment | Opus `medium` | onboard, spec, plan, architecture, the build loop's orchestrator, verify, code review |
| A light, well-scoped task with a clear input | Sonnet `medium` | the build and test agents, coding from the plan |
| Reading and summarizing, without judging | Haiku `medium` | research and explore subagents |
| The hardest and longest-running work | Fable `high` | work where Opus misses the target in its search |

When a task fits more than one situation, the higher one wins: a false pass in verify, for example, costs more than a stronger model.

## Where it applies

- **The session** runs at the model and effort the engineer opened it with, and a skill cannot change them. Skills and subagents declare neither, so the pair for a skill says which model and effort to open the session with.
- **Every subagent** starts at the pair of its situation, through the `model` and `effort` parameters of the tool that starts it.
- **Choosing the situation** is model behavior: it enters a skill as an instruction only with an eval that shows it helps ([principle 1](principles.md#1-no-instruction-without-an-eval)). Until then this document is the rule.
