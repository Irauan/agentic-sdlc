# Git conventions

Every repository that uses the Agentic SDLC follows these rules, for people and agents alike. They apply the language rule in [language.md](language.md).

## Commits

Write commit messages in English, following [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/): `<type>(<optional scope>): <description>`, such as `feat(triage): use sub-issues for split intakes`. Use `feat`, `fix`, `docs`, `refactor`, `test`, `perf`, `build`, `ci`, `style`, or `chore`. Mark a breaking change with `!` after the type or scope, or with a `BREAKING CHANGE:` footer.

## Branches

Name branches `<type>/<short-kebab-case-description>` with the same types, such as `feat/triage-rules` or `fix/resume-closed-split`. A branch that the [build loop](../skills/build-loop/SKILL.md) creates has the number of its issue before the description, such as `feat/41-build-loop`, so that it can be found from another machine.

Merge into `main` by squashing, so each branch lands as one commit whose message follows the commit rules. After the squash commit is on `main`, delete the branch locally (`git branch -D`) and on the remote.

Push a branch to the remote as soon as it has a commit, and push `main` right after merging into it. Work should not exist only locally once the task or session ends. The branch of a single task of the build loop, such as `feat/41-build-loop-task-2`, is the exception: it is never pushed, since the task joins the feature branch, which is.
