# Agent instructions

Before any commit or new branch, read [docs/git.md](docs/git.md) and follow its commit and branch conventions. Before committing a change to the plugin, read [docs/versioning.md](docs/versioning.md) and bump the version it asks for.

Every change to a skill or a stage follows the [principles](docs/foundation/principles.md). In particular, the agent decides alone what follows market practice and records it where the engineer can review it, and stops only for what is hard to revert, a product decision, a real ambiguity, or being stuck. It never changes the requested behavior or the architecture without the engineer's decision.
