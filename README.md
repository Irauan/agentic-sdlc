# Agentic SDLC

A Claude Code plugin that works as a personal software factory: agents that understand a project, specify, plan, build, verify and ship its work, with the engineer stepping in only when a decision is really theirs.

> **Status**: the plugin is being rebuilt from scratch. Every skill is rewritten through evals, following the [foundation documents](docs/foundation/README.md). The skills installed today come from the previous version and are not covered by evals yet.

## How it works

```
onboard -> spec -> plan -> build loop (test -> build -> verify) -> regression -> pull request + review -> ship -> retrospective
```

The [pipeline](docs/foundation/pipeline.md) describes each stage, and the [principles](docs/foundation/principles.md) say how decisions are made: no instruction without an eval, autonomy by default, the right model and effort per stage, and a harness that learns from its user.

## How it is built

No instruction enters a skill unless an [eval](docs/foundation/evals.md) shows that it improves the result against a baseline, over a fixed number of runs. The evals live in this repository and do not ship with the plugin.

## Installation

For every project on the machine:

```
claude plugin marketplace add Irauan/agentic-sdlc
claude plugin install agentic-sdlc@agentic-sdlc
```

For a single project, run the install inside it with `--scope project`. To test from a local clone, use the folder's path instead of `Irauan/agentic-sdlc`.

## Documentation

- [Foundation](docs/foundation/README.md): purpose, principles, pipeline, evals, models, onboarding and roadmap.
- [Git conventions](docs/git.md) and [versioning](docs/versioning.md).

Every artifact is written in English; chat replies follow the user's language.
