---
name: setup
description: Set up the current GitHub repository for the Agentic SDLC plugin, such as checking the GitHub CLI version and creating the labels the skills use. Use when adopting the plugin in a repository, or to check that a repository is still set up after a plugin update.
---

# Setup

Follow [docs/github-issues.md](../../docs/github-issues.md) for the repository. Run each step below in order. A step only adds what is missing: it never deletes, renames, or changes what the repository already has. Steps are safe to run again.

## GitHub CLI

Compare the version from `gh --version` with the one the [documents](../../docs/github-issues.md#documents) need. If it is older, say that intake, refinement, and design will not run until it is upgraded, and how to upgrade it the way it was installed, such as `winget upgrade --id GitHub.cli` or `brew upgrade gh`, or from https://cli.github.com. Do not upgrade it yourself. Go to the next step either way.

## Labels

1. Collect the required labels with their descriptions and colors from [docs/labels.md](../../docs/labels.md#required-labels) and [docs/playbooks.md](../../docs/playbooks.md).
2. List all of the repository's labels with `gh label list --limit 1000`; the default limit hides labels.
3. Show which required labels are missing, by exact name, and say that existing labels stay as they are. If none are missing, report that and go to the next step.
4. After one approval for the whole list, create each missing label with `gh label create <name> --description <description> --color <color>`, without `--force`, which would overwrite an existing label.
5. List the labels again and verify every required label exists.

## Report

Summarize each step: what was already in place, what was created, and anything that failed.
