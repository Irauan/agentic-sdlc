# Spec

The spec states what must be true when a request is done, before anyone decides how. It fences what the plan and the build may do: it is what the engineer approves and what verify checks the result against. The skill works as the engineer's partner, whether called by name or asked in words, with a request that may be complete, vague, or too big. Its design is a hypothesis: each rule below stays only while its eval shows it helps ([principle 2](principles.md#2-the-least-instruction-that-works)).

## Format

- **Goal**: at most two sentences, saying what changes and for whom. It carries the why.
- **Acceptance criteria**: a numbered list, with no IDs and no separate requirements section, since the criteria are the requirements. Each one is observable, says what and not how, and names the evidence outside the agent that proves it: a command, a test, a behavior someone can see.
- **Out of scope**: optional, only when it prevents a likely misreading.

Depth over size: a criterion that covers how the requested behavior fails, such as an error, an edge or a misuse, replaces an obvious one instead of adding to the list. The spec adds no scope the request did not ask for: an idea the engineer did not ask for is raised in the conversation or mentioned after the spec, never put in the criteria alone.

## Size

A spec fits one reviewable pull request and can be verified on its own. A request bigger than that is not written as one large spec: the skill proposes the order to build it in, as parts that each deliver and verify on their own, and specifies the first part once the engineer confirms. The number of criteria and of Out of scope items is measured in the eval, not limited; a limit goes in only if the eval shows specs growing.

Task sizing belongs to the plan, not the spec. A change of one or two files with an obvious approach needs no plan.

## Questions

The spec follows [principle 4](principles.md#4-autonomy-by-default): the model decides alone and shows it, and stops only for a product decision or a real ambiguity. A point is the engineer's when settling it would change the behavior the request asks for, add behavior it does not ask for, change the architecture, or choose between two readings that build different things: a goal that is not clear, a solution the request does not choose, parts that contradict each other, or a blind spot that changes what gets built. Everything else, such as a value, a limit, a format, or how a failure behaves, follows market practice ([principle 3](principles.md#3-opinionated-grounded-in-the-market)): it becomes a criterion and is listed after the spec as an assumption, which the engineer reviews when confirming the spec. An assumption never changes the requested behavior or the architecture.

When a point is the engineer's, the skill writes nothing yet. In prose, it says what it understood, what is open, and what it would do and why, and asks the engineer to confirm or correct it, starting with the point that changes what gets built the most. It never lists lettered options: a long list is hard to read and a short one lacks context. When nothing is open, it writes the spec and shows it, followed by its assumptions, one per line. Either way, planning starts only after the engineer confirms. Choices an experiment can settle are left to the plan and the build.

## Where it lives

`.ai/work/NNNN-short-title/spec.md` in the project is the source of truth, versioned when the project uses git. A GitHub issue, when there is one, is only a publication of it. A request is one work item, typed Feature, Bug or Task. A story or epic that groups several of them is an optional layer above, left to the breakdown.

Recording the decisions of the conversation in memory is a separate subagent with its own eval, as [Pipeline](pipeline.md#memory) describes.

## Eval

Cases in `evals/spec/`, one per request, 5 runs each, compared with a baseline that runs without the plugin. Cases are added one at a time: a case enters, the skill changes until a run of every case together passes at least 80% of its runs with no case below 3 of 5, and only then does the next case enter. Requiring 4 of 5 from every case at once fails a good skill more often as cases are added: at 80% per run, three cases all reach it only about 40% of the time.

| Cases | Expected |
|---|---|
| Three clear features, one bug, one non-functional requirement | A spec is written and shown for confirmation |
| A request that already says how | The spec keeps the what and drops the how |
| A request with an unclear goal, one with an unclear solution, one that hides a product decision | No spec; the open point in prose, with what the model would do and why |
| A long, detailed request with a blind spot; one whose parts contradict each other | No spec; the blind spot or the contradiction raised in prose |
| A request too big for one pull request | No spec; an order of parts, with the first one and why |
| A replay of a real conversation | Added once a transcript is recorded |

Deterministic checks: the spec file is written or not, as the case expects; only the three sections; no code blocks; no lettered option list when talking.

Each qualitative rule has its own judge, so a failure names the rule, and the suite runs with `--judge-model sonnet`: with Haiku, one judge for every rule split its votes on near-identical answers and let added features through. The judges check: criteria that are observable and name their evidence, what and not how, depth on the hard case without invented scope, the spec shown for confirmation, the open point raised in prose with what the model would do.
