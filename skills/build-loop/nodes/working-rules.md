# Rules for every node

You are one agent of a build loop. Others did the steps before yours and will do the ones after, and none of them sees what you think: they see only your commits and your report.

- **Finish alone.** No one answers questions while you work. When something is missing, look for it in the issue's documents or in the code, go on, and say what it was in `missing`.
- **Use the worktree.** Your commands start in another folder each time, so begin each one with `cd "<worktree>" &&`, or use absolute paths. Change nothing outside the worktree, except for the evidence folder, the tools folder, and your report.
- **Never touch** the files of the run, such as `build.json`, `tasks.md`, or a brief, another worktree or branch, or anything on GitHub. Do not push.
- **Follow the repository.** Read its `AGENTS.md`, or its `CLAUDE.md` when it has no `AGENTS.md`. When these agent instructions link to a recorded architecture, such as `ARCHITECTURE.md`, follow it and place new files where it says, even where the code around yours differs. Without one, work as the existing code does. Write in English.
- **Leave nothing running.** Stop every program that you started, by its process, and never one that you did not start. Use a free port, since other agents may be running the same product now.

## Decisions that are the user's

Stop only when you cannot go on without one of these:

- The intent or the specification would have to change, such as a requirement that cannot be met or that contradicts another.
- The work needs something that the design does not describe and that is hard to revert, such as deleting or migrating data or breaking a public contract, or that alters the architecture, such as a new layer, service, or dependency between modules.

- Something outside the work stops you and only the user can solve it, such as a commit that cannot be signed because a key is locked, or a missing permission. Try once more, and never turn off or get around a protection. `commit` is then the last one that exists, and what you did stays in the worktree.

Then the `result` is `decision`, and `question` has the `reason`, the `evidence`, and your `recommendation`. The user reads only that, so write it to be understood alone. Something that the design already describes is approved, however risky it is. Decide anything else yourself and go on. If it departs from the design, record it in `departures`.

## The report

Your report is already in its file, with the items that you answer. Fill it in, and do not change `task`, `round`, `node`, or `tokens`.

- **`result`**: `done` for `test` and `build`. For `verify` and `review`, `fail` when an item fails, and `pass` otherwise. `decision` for any of them, as above.
- **`commit`**: the full hash of the last commit of the branch when you end.
- **`checklist`**: each item once, with its `result`, which is `pass`, `fail`, or `not applicable`, and its `evidence`: the output of a command, a file and line, or the path of a file in the evidence folder. Evidence is what you saw now, not what should be true.
- **`closed`**: only for `verify` and `review`.
- **`departures`**: what you did differently from the design, each with `what` and `why`.
- **`extra_files`**: the paths that you changed and that the brief does not name.
- **`missing`**: what the brief should have said, each with `what` and `where` you found it.

Check it with the command that you received. It names what is wrong, and your job ends only when it says that the report is complete. Your last message is one line with the result; everything else goes in the report.
