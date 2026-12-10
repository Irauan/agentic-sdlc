# Working with issues

Shared rules for the skills that read and write GitHub issues.

## Repository

Work in the repository of the current working directory, resolved with `gh repo view --json nameWithOwner`. Use another repository only if the user names one or gives a full issue link. Ask for the repository if the directory is not a Git repository, has no GitHub remote, or has several remotes (such as a fork's `origin` and `upstream`) and the context does not settle which one to use.

## Tools

Use GitHub's issue tools or web interface to read and update issues directly.

## Labels

Labels follow [labels.md](labels.md). Reuse existing labels and preserve labels the change does not touch. When asking for approval, say which needed labels are missing from the repository, and create only the ones the user approves.

## Titles

Keep an issue's title to a short summary of what will be done, at most 60 characters, such as `Keep intake issue titles short`. Leave details, scope, and rationale to the body.

## Writes

Write titles, bodies, and comments in English, as [language.md](language.md) requires.

Change an issue's title only while it is in `backlog:draft`. Rewrite an issue's body only in intake, while it is in `backlog:draft`, or in refinement, which replaces it with the [refined format](refinement.md) when moving it out of `backlog:intake`. Design only adds its [two sections](design.md) to the end of a body in `backlog:refined`, replacing them if an interrupted run left them there. Other changes add to the body or comment without rewriting it.

After each write, re-read the result and verify it against what was approved. If a write returns a reference but the read fails, retry the read with that reference. If a write is uncertain and returns no reference, look for the expected result (matching title, body, and timing) before writing again. If you still cannot tell whether it happened, stop and report that the write is unconfirmed and that another write could create a duplicate.
