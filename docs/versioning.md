# Plugin versioning

The plugin follows the general rule in the [versioning template](../templates/versioning.md), which onboarding copies into every project. This page adds what is specific to the plugin.

The version lives only in `.claude-plugin/plugin.json`. Claude Code uses it to detect updates: a change merged without a new version does not reach installed copies.

What the plugin delivers is its skills, the docs and templates they read, and the manifests. For example, renaming a skill, a label, or a state that existing issues use is a major change, and a new skill or playbook is a minor one.

## Release

After the squash commit lands on `main`, tag it and push the tag:

```
claude plugin tag --push
```

This creates `agentic-sdlc--v<version>` and checks that `plugin.json` and the marketplace entry agree.
