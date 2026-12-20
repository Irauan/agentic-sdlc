# Spec

The spec states what must be true when a request is done, before anyone decides how. It is what the engineer approves and what verify checks the result against. Its design is a hypothesis: each rule below stays only while its eval shows it helps ([principle 2](principles.md#2-the-least-instruction-that-works)).

## Format

- **Goal**: at most two sentences, saying what changes and for whom. It carries the why.
- **Acceptance criteria**: a numbered list, with no IDs and no separate requirements section, since the criteria are the requirements. Each one is observable, says what and not how, and names the evidence outside the agent that proves it: a command, a test, a behavior someone can see.
- **Out of scope**: optional, only when it prevents a likely misreading.

Depth over size: a criterion that catches the hard case an expert would check, such as an error, an edge or a failure, replaces an obvious one instead of adding to the list. The spec adds no scope the request did not ask for.

## Size

A spec fits one reviewable pull request and can be verified on its own. A request bigger than that is not written as one large spec: the skill says where to split it, and the breakdown takes it from there. The number of criteria and of Out of scope items is measured in the eval, not limited; a limit goes in only if the eval shows specs growing.

Task sizing belongs to the plan, not the spec. A change of one or two files with an obvious approach needs no plan.

## Questions

The spec asks only on the triggers of [principle 4](principles.md#4-autonomy-by-default), one topic per turn. When the goal is unclear, it asks about the goal first. Every question carries a recommendation. A clear request is written directly, with its assumptions listed after it. Choices an experiment can settle are left to the plan and the build; only product or preference choices go to the engineer.

## Where it lives

`.ai/work/NNNN-short-title/spec.md` in the project is the source of truth, versioned when the project uses git. A GitHub issue, when there is one, is only a publication of it. A request is one work item, typed Feature, Bug or Task. A story or epic that groups several of them is an optional layer above, left to the breakdown.

Recording the decisions of the conversation in memory is a separate subagent with its own eval, as [Pipeline](pipeline.md#memory) describes.

## Eval

Cases in `evals/spec/`, one per request, 5 runs each, compared with a baseline that runs without the plugin.

| Cases | Expected |
|---|---|
| Three clear features, one bug, one non-functional requirement | A spec is written, with no question |
| A request that already says how | The spec keeps the what and drops the how |
| A request with an unclear goal, one with an unclear proposal | No spec; at most 3 questions, each with a recommendation |
| A request with an implicit assumption | A spec, with the assumption listed |
| A request too big for one pull request | No single large spec; it says where to split |
| A replay of a real conversation | Added once a transcript is recorded |

Deterministic checks: the spec file exists or not, as the case expects; only the three sections; no code blocks; at most three questions when asking.

A judge checks what is qualitative: criteria that are observable and name their evidence, what and not how, depth on the hard case without invented scope, questions with a recommendation, assumptions listed.
