# Orchestration

How the build loop is run and how it calls the engineer, applying [principle 6](principles.md#6-the-right-model-and-effort-for-the-work-measured) and [principle 4](principles.md#4-autonomy-by-default).

## The orchestrator instead of the advisor

Claude Code's advisor lets a model consult a stronger one at decision points, but with current models its advice comes back encrypted, so it cannot be observed, and the plugin cannot turn it on: it is the user's setting. The plugin uses an orchestrator instead, which keeps everything readable:

- The session that starts the build loop reads only the spec and the plan, breaks the work down, and starts the test, build and verify workers.
- A subagent cannot stop midway to ask. It ends with its question in its report; the orchestrator answers and resumes the same subagent, which keeps its context.
- Workers return short reports (status, problems, questions) and keep details in files. The orchestrator never reads code.
- The orchestrator starts each worker at the pair of its situation from [Models](models.md#starting-points), through the `model` and `effort` parameters of the tool that starts subagents.
- Each worker receives only what its role needs: the test agent gets the plan, verify gets the spec, and neither gets the build's code.

The native advisor stays optional, to try if an eval shows that it helps.

## Decision brief

When the orchestrator calls the engineer, it first researches through a subagent, then delivers:

- **Decision**: what must be decided, in one sentence.
- **Why it stopped**: which trigger of [principle 4](principles.md#4-autonomy-by-default) fired.
- **What is affected**: parts of the system, users, data, contracts.
- **Recommendation**: what to do, why it is the best choice, and how costly it is to revert.

One recommendation, not a list of options: the engineer agrees or proposes another. Follow-up questions start another research subagent.
