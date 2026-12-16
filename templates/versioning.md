# Versioning

Versions follow [Semantic Versioning](https://semver.org/): `MAJOR.MINOR.PATCH`.

## When to bump

Bump the version in the same branch as any change to what the project delivers. Pick the bump from the change's effect, in line with its [commit type](git.md):

- **Major**: a breaking change (`!` or `BREAKING CHANGE:`), such as removing or renaming something that users or other systems depend on.
- **Minor**: a new capability (`feat`).
- **Patch**: a fix or adjustment that keeps behavior compatible (`fix`, `perf`, or `docs` that change behavior).

Changes that do not reach what the project delivers, such as CI or repository-only docs, keep the version. If a branch has several changes, use the largest bump.

## Release

After the squash commit lands on the default branch, tag it and push the tag.
