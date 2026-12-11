# Working with issues

Shared rules for the skills that read and write GitHub issues.

## Repository

Work in the repository of the current working directory, resolved with `gh repo view --json nameWithOwner`. Use another repository only if the user names one or gives a full issue link. Ask for the repository if the directory is not a Git repository, has no GitHub remote, or has several remotes (such as a fork's `origin` and `upstream`) and the context does not settle which one to use.

## Tools

Use GitHub's issue tools or web interface to read and update issues directly.

## Documents

A specification and a design are documents attached to the issue: [issue artifacts](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/using-artifacts-with-issues) named `spec.md`, in the [refined format](refinement.md), and `design.md`, in the [design format](design.md). An issue has at most one of each. When a run of the [build loop](../skills/build-loop/SKILL.md) ends, it adds `tasks.md`, the progress of the tasks, and `build.md`, the record of the run, both in the [build format](build.md). Scripts write these two, and nothing else edits them.

Issue artifacts are in public preview. They need GitHub CLI 2.103.0 or later, and GitHub Enterprise Server does not support them. A stage skill checks `gh --version` before it starts, comparing the parts as numbers (2.97.0 is older than 2.103.0). If it is older, the skill writes nothing to GitHub, says which version it needs, and stops.

- **Read.** List the documents with `gh issue artifact list <issue> --json number,name,body` and match the exact name. `gh issue view` does not show them, and issue search does not find their text.
- **Write.** If there is none with that name, create it with `gh issue artifact create <issue> --name spec.md --body-file <file>`. If there is one, update it by its number with `gh issue artifact edit <issue> <number> --body-file <file>`, which keeps the earlier versions. GitHub accepts a repeated name, so always list before creating, and again after an uncertain write.
- **Repeated name.** If more than one document has the name, stop, show the user each one, and ask which to delete. A deleted document cannot be restored.
- **Verify.** List again and compare the text with what was approved, ignoring line endings and a final line break. Writing the same text again adds no version.

Writing a document does not change the issue's update time or its timeline, so reread the document itself to know whether it changed.

## Labels

Labels follow [labels.md](labels.md). Reuse existing labels and preserve labels the change does not touch. When asking for approval, say which needed labels are missing from the repository, and create only the ones the user approves.

## Issue types

An issue's type is its [playbook](playbooks.md): `Feature` or `Bug`. Take the playbook only from the type, never from a `playbook:` label, which earlier versions of the plugin used and [setup](../skills/setup/SKILL.md) migrates.

- **Available.** List the repository's types with `gh api graphql -f owner=<owner> -f name=<name> -f query='query($owner: String!, $name: String!) { repository(owner: $owner, name: $name) { issueTypes(first: 100) { nodes { name isEnabled } } } }'`. A type that is not listed or not enabled is missing, and both are when the repository lists none. The plugin does not create or enable types.
- **Read.** Ask for `issueType` in the `--json` fields of `gh issue view` or `gh issue list`.
- **Set.** Use `--type <type>` with `gh issue create` or `gh issue edit`.
- **Verify.** Read the issue again and compare its type with the one approved.

## Titles

Keep an issue's title to a short summary of what will be done, at most 60 characters, such as `Keep intake issue titles short`. Leave details, scope, and rationale to the body.

## Writes

Write titles, bodies, and comments in English, as [language.md](language.md) requires.

Change an issue's title only while it is in `backlog:draft`. Rewrite an issue's body only in intake, while it is in `backlog:draft`. It holds the original idea, so refinement, design, and the build leave it unchanged and write [documents](#documents) instead. Other changes add to the body or comment without rewriting it.

After each write, re-read the result and verify it against what was approved. If a write returns a reference but the read fails, retry the read with that reference. If a write is uncertain and returns no reference, look for the expected result (matching title, body, and timing) before writing again. If you still cannot tell whether it happened, stop and report that the write is unconfirmed and that another write could create a duplicate.
