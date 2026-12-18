# Memory

This is this repository's copy of the [template](../../templates/memory.md).

This folder is the harness's memory of the project: what was said, decided and learned while building it. It follows the four levels of [CoALA](https://arxiv.org/abs/2309.02427) (Cognitive Architectures for Language Agents). Each level has its own folder and format, so any agent can read it, not only the one that wrote it.

Everything here is versioned except `working/`.

## Working: `working/`

The raw record of every session, as each agent writes it, split by agent: `working/claude-code/` holds Claude Code's transcripts. It is the source the other levels are derived from, and it is never edited.

- `<session-id>.jsonl`: the session's transcript, one JSON record per line.
- `<session-id>/subagents/`: the transcripts of the subagents it started.

A `Stop` hook copies them at the end of every turn, into the main worktree even when the session runs in another worktree. Compaction only appends to a transcript, so the copy keeps everything said before it. The folder ignores itself with its own `.gitignore`, since transcripts are large and can hold secrets.

## Episodic: `episodic/`

Notes per session, like meeting notes: what was asked, what was done, what went wrong. Not written yet; the retrospective defines them.

## Semantic: `semantic/`

Facts and decisions about the project, one folder per kind.

- `semantic/decisions/`: one decision per file, in [MADR](https://adr.github.io/madr/) format, named `NNNN-short-title.md`. Decisions of every kind belong here, product and process as well as architecture. A decision is never rewritten: a new one supersedes it and the old one says so in its status.

## Procedural

How to work: the project's `AGENTS.md`, the docs it links and the skills. They live where agents already load them, so this level has no folder here.
