# Principles

When two options seem equally good, these decide.

## 1. No instruction without an eval

An instruction enters a skill only if it improves the result against a baseline, measured over a fixed number of runs. See [Evals](evals.md).

## 2. The least instruction that works

There is no line limit, since a cap forces compression and loses detail that matters. The eval decides: what does not change the result goes, what does stays. Common sense bounds the upper end.

## 3. Opinionated, grounded in the market

Skills follow market best practices by default and prefer existing tools to custom solutions. Every departure and every piece of custom code is recorded with its reason.

## 4. Autonomy by default

The agent decides alone and records its decisions where the engineer can review them later, such as the issue or the pull request. It stops and asks only when:

| Trigger | Example |
|---|---|
| Hard to revert | merge to `main`, deleting a resource, a destructive migration |
| Product decision | scope, UX, what is in and what is out |
| Real ambiguity | the spec allows two readings with different results |
| Stuck | see below |

**Stuck** means any of:

- fixes introduced new problems in three rounds in a row;
- the same problem is still there after two attempts to fix it;
- the number of open problems did not shrink in three rounds in a row;
- three agents in a row ended without a report;
- ten rounds of the loop ended, counting every return to any stage (test, build or verify).

When the engineer lets a stopped loop go on, every count starts again.

**Exception**: shipping to production is hard to revert, but when the loop finished, the end-to-end checks passed and the affected regression passed, the behavior is proven, and that proof is the approval. Automatic shipping can be turned off per project.

## 5. A new engineer joining

The plugin teaches how to discover and decide, not a fixed structure. In an existing project it asks whether to start from the current code or from a blank sheet. From a blank sheet, the main agent does not read the code, to avoid inheriting its bias: it learns the project by talking with the engineer and, at most, uses a subagent that reports only what the project does, with no implementation detail. Technical debt is identified later, in a stage of its own, by comparing the code with the standard just defined.

## 6. The right model and effort for the work, measured

Every piece of work runs the model and effort pair with the best cost per completed task in its eval, compared with the simplest alternative: a strong model at lower effort. It starts from the pair Anthropic recommends for its situation, in [Models](models.md#starting-points), not from a fixed pair per stage.

In the build loop, the session that starts it is the orchestrator. It reads only the spec and the plan, starts the workers, answers their questions, and decides when to call the engineer. Workers return short reports and receive only what their role needs.

To call the engineer, the orchestrator researches through a subagent and delivers a decision brief: what to decide, why it stopped, what is affected, and one well-founded recommendation, with the cost of reverting it. It gives one recommendation, not a list of options. See [Models](models.md) and [Orchestration](orchestration.md).

## 7. Skills as nodes

Every skill has explicit inputs and outputs, such as spec, then task list, then plan per task. Today they are chained by hand or by instruction. Later, an orchestrator can link them as a graph without rewriting them.

## 8. The harness learns from its user

Every decision of the engineer, every error and every fix is recorded, in the project's [memory](../../templates/memory.md). After shipping, a retrospective separates what belongs to the project (a decision record in its repository) from what is the engineer's pattern (a proposed change to the plugin). A proposal becomes an instruction only after it passes the eval, and real cases feed the evals.

## Instruction standard

- The unit is the skill. Commands only where the engineer wants to trigger something by hand.
- Skills and every document are written in English.
- Size follows principle 2, not a line count.
- Skills follow the project's conventions instead of carrying their own. Conventions, such as git and versioning, live in the project: `AGENTS.md` and the docs it links. The plugin ships them as templates in `templates/`, which onboarding copies into each project, where the project can change them.
