# Git conventions

This is this repository's copy of the [template](../templates/git.md) that onboarding copies into every project. Every artifact is written in English, as [language.md](language.md) describes.

## Branches

Every branch belongs to an issue.

- **Feature branch**: `<type>/issue-<number>-<short-kebab-case-description>`, such as `feat/issue-41-user-login`. It holds the whole issue and merges into the default branch.
- **Task branch**: `<type>/issue-<number>/<short-kebab-case-task>`, such as `feat/issue-41/validate-email`. It holds one task of the issue and merges into the feature branch. An issue with a single task has only the feature branch.

Since `-` sorts before `/`, the feature branch lists first and its task branches right after it.

Use the commit types below as branch types. Push a branch to the remote as soon as it has a commit, so work never exists only locally once a task or session ends.

## Pull requests

Every branch merges through a pull request into the branch it came from: a task branch into its feature branch, a feature branch into the default branch. Reviewing small task pull requests keeps code review manageable.

The description of every pull request has a line listing the issues it relates to, such as `Issues: #41, #42`. Do not use closing keywords such as `Closes` or `Fixes`: an issue is done when its work is deployed, not when its pull request merges, so the process closes it.

Merge by squashing, so each branch lands as one commit that can be reverted on its own. Right after it merges, delete the branch, locally and on the remote, and remove its worktree if it has one. This holds for every target branch, not only the default one.

## Commits

Follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/): `<type>(<optional scope>): <description>`, such as `feat(auth): validate email on sign-up`. Use `feat`, `fix`, `docs`, `refactor`, `test`, `perf`, `build`, `ci`, `style`, or `chore`. Mark a breaking change with `!` after the type or scope, or with a `BREAKING CHANGE:` footer.

A squash commit, which is what remains in the history and feeds the changelog, also has a short body: what changed and why, in a few lines, then the `Issues:` line. Intermediate commits on a branch may have only the header, since the squash replaces them.
