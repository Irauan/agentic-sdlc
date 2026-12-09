# Plugin versioning

The plugin version lives only in `.claude-plugin/plugin.json` and follows [Semantic Versioning](https://semver.org/). Claude Code uses it to detect updates: a change merged without a new version does not reach installed copies.

## When to bump

Bump the version in the same branch as any change to what the plugin delivers: the skills, the docs they read, or the manifests. Pick the bump from the change's effect, in line with its [commit type](git.md):

- **Major**: a breaking change (`!` or `BREAKING CHANGE:`), such as renaming a skill, a label, or a state that existing issues use.
- **Minor**: a new capability (`feat`), such as a new skill or playbook.
- **Patch**: a fix or adjustment that keeps behavior compatible (`fix`, `perf`, or `docs` that change what a skill does).

Changes that do not reach the plugin's behavior (README, CI, repository-only docs) keep the version. If a branch has several changes, use the largest bump.

## Release

After the squash commit lands on `main`, tag it and push the tag:

```
claude plugin tag --push
```

This creates `agentic-sdlc--v<version>` and checks that `plugin.json` and the marketplace entry agree.
