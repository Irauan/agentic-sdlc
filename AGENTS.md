# Agent instructions

Before any commit or new branch, read [docs/git.md](docs/git.md) and follow its commit and branch conventions. Before committing a change to the plugin, read [docs/versioning.md](docs/versioning.md) and bump the version it asks for.

## Foundation

The plugin is being rebuilt from the [foundation documents](docs/foundation/README.md). Read them before changing a skill. In short:

1. **No instruction without an eval**: an instruction enters a skill only if it beats the baseline over a fixed number of runs ([evals](docs/foundation/evals.md)).
2. **The least instruction that works**: no line limit; the eval decides what stays.
3. **Opinionated, grounded in the market**: follow best practices and existing tools; record every departure with its reason.
4. **Autonomy by default**: stop only for what is hard to revert, product decisions, real ambiguity, or being stuck.
5. **A new engineer joining**: teach how to discover and decide, not a fixed structure.
6. **The right model and effort per stage, measured**, with the build loop orchestrated by the session that starts it ([models](docs/foundation/models.md)).
7. **Skills as nodes**: explicit inputs and outputs.
8. **The harness learns from its user**, through evals.

The full text is in [principles](docs/foundation/principles.md). Skills and documents are written in English.
