---
name: setup
description: Set up the current GitHub repository for the Agentic SDLC plugin, such as checking the GitHub CLI version and the issue types, creating the labels the skills use, and migrating `playbook:` labels from earlier versions to issue types. Use when adopting the plugin in a repository, or to check that a repository is still set up after a plugin update.
disable-model-invocation: true
---

# Setup

Follow [docs/github-issues.md](../../docs/github-issues.md) for the repository and the issue types. Run each step below in order. A step only adds what is missing: it never deletes, renames, or changes what the repository already has, except [Playbook labels](#playbook-labels) and [Designed issues](#designed-issues), which migrate with the user's approval, and [Architecture](#architecture), which only reports. Steps are safe to run again.

## GitHub CLI

Compare the version from `gh --version` with the one the [documents](../../docs/github-issues.md#documents) need. If it is older, say that intake, refinement, the plan, and the build loop will not run until it is upgraded, and how to upgrade it the way it was installed, such as `winget upgrade --id GitHub.cli` or `brew upgrade gh`, or from https://cli.github.com. Do not upgrade it yourself. Go to the next step either way.

## Issue types

Check that the repository has the types `Feature` and `Bug`, as [github-issues.md](../../docs/github-issues.md#issue-types) describes, and report both. If one is missing, say which, and that intake will not run without both. Do not create or enable it yourself. Go to the next step either way.

## Labels

1. Collect the required labels with their descriptions and colors from [docs/labels.md](../../docs/labels.md#required-labels).
2. List all of the repository's labels with `gh label list --limit 1000`; the default limit hides labels.
3. Show which required labels are missing, by exact name, and say that existing labels stay as they are. If none are missing, report that and go to the next step.
4. After one approval for the whole list, create each missing label with `gh label create <name> --description <description> --color <color>`, without `--force`, which would overwrite an existing label.
5. List the labels again and verify every required label exists.

## Playbook labels

Earlier versions of the plugin recorded an issue's [playbook](../../docs/playbooks.md) in the labels `playbook:feature` and `playbook:bug`; now it is the type `Feature` or `Bug`. If the repository has neither label, say there is nothing to migrate and go to the next step. If it has one and a type is missing, say the migration needs both types, change nothing in this step, and go to the next step.

1. List every open and closed issue with either label, with its type, such as `gh issue list --label playbook:feature --state all --limit 1000 --json number,title,state,issueType,labels`. Compare the number of issues with the label's own count, from `gh api graphql -f owner=<owner> -f name=<name> -f label=playbook:feature -f query='query($owner: String!, $name: String!, $label: String!) { repository(owner: $owner, name: $name) { label(name: $label) { issues { totalCount } } } }'`. If they differ, list again with a higher limit, and do not go on until they match.
2. Show the issues in three groups: those that will get a type from their label, those whose type already matches it, and those that disagree, because they have another type, such as `Task`, or both labels. For each one that disagrees, recommend `Feature` or `Bug` with the reason and ask which is right. Say that both labels will then be deleted from the repository, which cannot be undone, and how many pull requests will lose one (`gh pr list --label <name> --state all --limit 1000 --json number`), since a pull request has no type.
3. Wait for one explicit approval of the whole migration, with every disagreement settled. Without it, change nothing in this step.
4. Set each approved type with `gh issue edit <issue> --type <type>`, on closed issues too. Leave the labels on the issues: they show what is left if the run is interrupted.
5. List the issues and the label counts again. Go on only if every listed issue has its approved type and no new one appeared. Otherwise keep both labels, report which issues are left, and say that running setup again finishes them.
6. Delete the labels that exist with `gh label delete <name> --yes`, and list the repository's labels to verify that they are gone. Leave any other `playbook:` label and report it.

After a migration, say that other open Claude Code sessions need `/reload-plugins`, since the hook of an earlier version still looks for the labels.

## Designed issues

Before version 0.18.0, design was a step of the backlog lane: it wrote `design.md` and set `backlog:designed`. Now it is [build-plan](../build-plan/SKILL.md), the first step of the build lane, which writes `plan.md` and sets `lane:build` with `build:planned`. If the repository has no `backlog:designed` label and no open issue in `lane:build` has a `design.md`, say there is nothing to migrate and go to the next step.

1. List the open issues with `backlog:designed`, and the open issues in `lane:build`, with `--state open --limit 1000`, and read the documents of each, as [github-issues.md](../../docs/github-issues.md#documents) describes.
2. Show what changes for each one: an issue in `backlog:designed` goes to `lane:build` with `build:planned`, and its `design.md` is renamed to `plan.md`; an issue already in `lane:build` keeps its labels, and only its `design.md` is renamed. Show apart any issue that has both a `design.md` and a `plan.md`, or `backlog:designed` without a `design.md`, and change nothing for it: it has to be planned again. Say that the `backlog:designed` label will then be deleted from the repository, which cannot be undone, and how many closed issues and pull requests will lose it.
3. Wait for one explicit approval of the whole migration. Without it, change nothing in this step.
4. For each approved issue, rename the document with `gh issue artifact edit <issue> <number> --name plan.md`, which keeps its history, and then, for one in `backlog:designed`, replace `lane:backlog` and `backlog:designed` with `lane:build` and `build:planned` in a separate command. Verify the documents and the labels of each one.
5. List again. Go on only if no open issue has `backlog:designed` and no approved issue has a `design.md`. Otherwise keep the label, report which issues are left, and say that running setup again finishes them.
6. Delete `backlog:designed` with `gh label delete backlog:designed --yes`, and list the repository's labels to verify that it is gone.

## Architecture

Find the repository's recorded architecture as [docs/architecture-format.md](../../docs/architecture-format.md#finding-the-architecture) says, by the link in `AGENTS.md`, or `CLAUDE.md` when there is no `AGENTS.md`, without searching for an unlinked one. If it exists, say that the repository has a recorded architecture and name the file. Otherwise, say that it has no recorded architecture and that the [`agentic-sdlc:architecture`](../architecture/SKILL.md) skill can define one; a file that nothing links to is not a recorded architecture. Create nothing, change no file, and do not wait for an answer: go to the next step either way.

## Report

Summarize each step: what was already in place, what was created, migrated, or deleted, and anything that failed.
