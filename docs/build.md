# Build record

The build loop keeps everything it knows about a run in one folder of the main checkout, `.worktrees/build-<issue>/`, which Git ignores. The scripts in `scripts/build/` read and write it, and only the main session of the loop runs the ones that change it. This document is the contract between them.

| In the folder | What it is | Who writes it |
|---|---|---|
| `build.json` | The [data](#buildjson) of the run. Everything else comes from it | The scripts, through `record.sh` |
| `tasks.md` | The [progress list](#tasksmd) | `tasks.sh` |
| `build.md` | The [record](#buildmd) for people | `render.sh` |
| `spec.md`, `design.md` | Copies of the issue's documents, taken when the run started | `start.sh` |
| `briefs/<task>.md` | What the agents of a task receive | `brief.sh` |
| `nodes/<task>-<round>-<node>.md` | What the agent of a node receives: its brief, its worktree, its checklist, the open findings, what the user answered, and why it starts | `prompt.sh` |
| `nodes/<task>-<round>-<node>.json` | The [report](#report-of-a-node) of that agent | `prompt.sh` writes it with the items to answer, and the agent fills it in |
| `changing/` | Exists only while a script changes the data, so that two never do it at once | `record.sh` |
| `tests-<task>.pid` | Exists only while the tests of a task run, with the process that runs them | `run-tests.sh` |
| `state.txt` | The labels that the issue got last, so that GitHub is used only to change them | `state.sh` |
| `gate.txt` | What the `Stop` hook last told the session, and how many times in a row. After five, the turn ends and the user sees it | `scripts/build-gate.sh` |
| `feature/`, `task-<number>/` | The worktrees of the feature branch and of each task | `worktree.sh` |
| `verify-<task>-<number>/` | The clean copy that a verification uses | `prompt.sh` |
| `tools/` | What the agents install to do their work, such as Playwright | The agents |
| `evidence/` | Screenshots and long outputs that a report names | The agents, and `run-tests.sh` |

## Words

- A **task** is named by its number in `design.md`. `all` is the pass over the whole issue. An issue with a single task has only `all`, which does the work of both.
- A **node** is `test`, `build`, `run-tests`, `verify`, or `review`. A script does `run-tests`, and an agent does each of the others.
- A **run** is one execution of a node. It has a number that is never used again.
- A **round** is one pass of a task through its nodes. The first is 1, and each return to `test` or `build` starts the next.
- An **item** is one line of a checklist. Its identifier is the same in every round.

| Item | What it asks | Nodes |
|---|---|---|
| `requirement-8`, `scenario-8.1` | A requirement or a scenario that the task completes. For `all`, every one | test, verify, review |
| `check-1` | A check of the task without a citation, by its position among them | test, review |
| `manual-2.1` | A locked manual check, by its task and its position in the task's newest lock. For `all`, every one | verify |
| `contribution-7` | A requirement or a scenario that the task contributes to is not contradicted | review |
| `file-<path>` | A changed file | review |
| `principle-P2` | A principle marked for review | review |
| `tests-prove` | The locked tests prove what they say | review |
| `conventions` | The change follows the repository's conventions | review |
| `task-3` | The task was delivered, or its departure is recorded. Only for `all` | review |
| `done-4` | An item of the definition of done, by its number. Only for `all` | run-tests, verify, review |
| `locked-tests` | The locked tests of the task pass | build, run-tests |

In an issue with several tasks, `all` starts after each task answered its own items, so there `test` has no items, and `review` has no `check-` ones.

The items of the definition of done are answered by the node that has the evidence: 1 and 4 by `run-tests`, 2 and 3 by `verify`, and 5, 6, and 8 by `review`. Item 7, that every finding is closed, is not in any checklist: `verdict.sh` reads it from the record.

For `verify`, a task has its scenarios and manual checks, and only `all` has the requirements. A task with neither scenarios nor manual checks skips `verify`.

Times are in UTC, as in `2026-12-10T22:00:00Z`. A commit is its full hash. A value that does not exist yet is `null`, and a list with nothing is `[]`, so a missing field is always an error.

## build.json

```json
{
  "issue": 41,
  "session": "c5e11d21-f887-4d97-8252-8c633a4c9b4e",
  "started_at": "2026-12-10T22:00:00Z",
  "updated_at": "2026-12-10T23:10:00Z",
  "ended": null,
  "slots": 3,
  "branch": "feat/41-build-loop",
  "base": "b85a063d1c7f0e0f5a3e0c8b6a2d4f1e9c7b5a30",
  "pull_request": null,
  "commands": {
    "tests": "npm test",
    "architecture": null,
    "start": "`npm start`, then open http://localhost:3000"
  },
  "tasks_md_hash": null,
  "tasks": [],
  "work": {
    "1": {
      "state": "running",
      "step": "build",
      "round": 2,
      "counted_from": 1,
      "branch": "feat/41-build-loop-task-1",
      "worktree": "I:/repo/.worktrees/build-41/task-1",
      "active": [
        {
          "node": "build",
          "round": 2,
          "agent": "Issue 41, task 1, build, round 2",
          "findings": [1],
          "from": "3f1c9a52b7d8e6f4a1b2c3d4e5f60718293a4b5c",
          "started_at": "2026-12-10T23:09:00Z",
          "tokens": null,
          "lost": 0,
          "reason": null
        }
      ],
      "passed": null,
      "joined": null
    },
    "all": {
      "state": "waiting",
      "step": null,
      "round": 0,
      "counted_from": 1,
      "branch": "feat/41-build-loop",
      "worktree": null,
      "active": [],
      "passed": null,
      "joined": null
    }
  },
  "locks": [
    {
      "task": 1,
      "commit": "0a1b2c3d4e5f60718293a4b5c6d7e8f901234567",
      "command": "npm test -- labels",
      "files": [
        { "path": "tests/labels.test.js", "hash": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08" }
      ],
      "checks": ["The label is readable on a dark background."],
      "checks_hash": "60303ae22b998861bce3b28f33eec1be758a213c86c93c076dbe9f558c11c752",
      "reason": null,
      "supported_by": null,
      "corrections": []
    }
  ],
  "runs": [
    {
      "number": 1, "task": 1, "round": 1, "node": "test", "result": "done",
      "from": "b85a063d1c7f0e0f5a3e0c8b6a2d4f1e9c7b5a30", "commit": "0a1b2c3d4e5f60718293a4b5c6d7e8f901234567",
      "started_at": "2026-12-10T22:01:00Z", "ended_at": "2026-12-10T22:06:00Z", "tokens": 41000,
      "received": [],
      "checklist": [
        { "item": "requirement-1", "result": "pass", "evidence": "tests/labels.test.js:4" }
      ],
      "departures": [], "extra_files": [], "missing": [], "closed": [], "has_lock": true, "failures": []
    },
    {
      "number": 2, "task": 1, "round": 1, "node": "build", "result": "done",
      "from": "0a1b2c3d4e5f60718293a4b5c6d7e8f901234567", "commit": "3f1c9a52b7d8e6f4a1b2c3d4e5f60718293a4b5c",
      "started_at": "2026-12-10T22:07:00Z", "ended_at": "2026-12-10T22:15:00Z", "tokens": 62000,
      "received": [],
      "checklist": [
        { "item": "locked-tests", "result": "pass", "evidence": "npm test -- labels: 3 passed" }
      ],
      "departures": [], "extra_files": [], "missing": [], "closed": [], "has_lock": false, "failures": []
    },
    {
      "number": 3, "task": 1, "round": 1, "node": "run-tests", "result": "pass",
      "from": "3f1c9a52b7d8e6f4a1b2c3d4e5f60718293a4b5c", "commit": "3f1c9a52b7d8e6f4a1b2c3d4e5f60718293a4b5c",
      "started_at": "2026-12-10T22:16:00Z", "ended_at": "2026-12-10T22:17:00Z", "tokens": null,
      "received": [],
      "checklist": [
        { "item": "locked-tests", "result": "pass", "evidence": "npm test -- labels: 3 passed" }
      ],
      "departures": [], "extra_files": [], "missing": [], "closed": [], "has_lock": false, "failures": []
    },
    {
      "number": 4, "task": 1, "round": 1, "node": "review", "result": "fail",
      "from": "3f1c9a52b7d8e6f4a1b2c3d4e5f60718293a4b5c", "commit": "3f1c9a52b7d8e6f4a1b2c3d4e5f60718293a4b5c",
      "started_at": "2026-12-10T22:18:00Z", "ended_at": "2026-12-10T22:24:00Z", "tokens": 38000,
      "received": [],
      "checklist": [
        { "item": "file-src/labels.js", "result": "pass", "evidence": "src/labels.js:1-30 only reads labels." },
        { "item": "requirement-1", "result": "fail", "problem": "A space after the comma stays in the label.",
          "evidence": "`labels \"a, b\"` prints `[ b]`.", "breaks": "requirement-1", "place": "src/labels.js:12", "harm": "The label is not found, so the issue is skipped.",
          "since": "3f1c9a52b7d8e6f4a1b2c3d4e5f60718293a4b5c", "send_to": "build", "known": null, "finding": 1 }
      ],
      "departures": [], "extra_files": [], "missing": [], "closed": [], "has_lock": false, "failures": []
    }
  ],
  "findings": [
    {
      "number": 1,
      "problem": "A space after the comma stays in the label.",
      "evidence": "`labels \"a, b\"` prints `[ b]`.",
      "breaks": "requirement-1",
      "place": "src/labels.js:12",
      "harm": "The label is not found, so the issue is skipped.",
      "found": { "task": 1, "round": 1, "run": 4 },
      "since": "3f1c9a52b7d8e6f4a1b2c3d4e5f60718293a4b5c",
      "introduced": { "task": 1, "round": 1, "run": 2 },
      "origin": "new",
      "sent_to": "build",
      "attempts": 0,
      "again": [],
      "closings": [],
      "status": "",
      "status_run": null,
      "status_evidence": null
    }
  ],
  "questions": []
}
```

The example shows a task that went back to build after its first review, with `tasks` left empty and most checklist items left out.

The run:

- `session` is the Claude Code session that the run belongs to. The hooks do nothing in any other.
- `ended` is `null` while the run goes on. `end.sh` ends it. Then it has `at`, `how` (`pull request`, `returned`, or `stopped`), `finished`, which is true only when the whole issue passed, and, for a returned issue, the label that it goes `to`.
- `base` is the commit where the feature branch started.
- `commands` has the **Commands** of `design.md`: `tests` and `architecture` are run as they are, and `start` is text for the agents. Each is `null` when the design says `none`.
- `tasks_md_hash` is the hash of `tasks.md` as the script last wrote it, so a change made by hand is noticed.
- `tasks` has the tasks of `design.md`. `scripts/design-tasks.sh` prints them, and the commands, in this form.

**`work`** has the progress of each task, and of `all`:

- `state` is `waiting` before it starts, `running`, `asking` while it waits for the user, `passed`, or `joined` when its work is in the feature branch. `all` never joins.
- `step` is `test`, `build`, `run-tests`, `check` for verification and review together, `join`, or `conflict` when the task could not join. A conflict goes back to `build` in a new round. It keeps its value while the state is `asking`, so that the work can go on from there.
- `counted_from` is the first round that counts for the conditions that stop the loop. It moves when the user lets a stopped loop go on.
- `active` has each node that started and has no report yet: the `agent`, which is the description that the agent is started with and the name that the hook finds in its list of running agents; the numbers of the `findings` it received; the commit it started `from`; its `tokens`, when Claude Code says them before the report is taken in; how many times it was `lost`; and the `reason` that it was given, such as a conflict to solve.
- `passed` is the commit that got the PASS, and `joined` the merge commit.

**`locks`** grows with each lock. The newest lock that has a file is the one that counts for it. A hash is SHA-256 of the text without carriage returns, and `checks_hash` is the one of the manual checks, one per line. `checks` has every manual check of the task that is still valid, and `command` runs every locked test of the task, so the newest lock is enough for both. `command` is `null` only when the task has no locked file. A second lock of the same task, or one of a file that another task locked, needs `reason` and `supported_by`, the requirement that supports it, and lists in `corrections` each changed expectation.

**`runs`** has one entry per finished run. `from` is the commit where it started and `commit` the one where it ended, so the commits between the two are its work; for a node that changes nothing, they are the same. `result` is `done` or `decision` for `test` and `build`, `pass` or `fail` for the others, and also `decision` for `verify` and `review`. `received` has the numbers of the findings that the node received. `findings.sh` writes in each fail the number of its `finding`, which is `null` until then. `tokens` is `null` for a script, and when Claude Code did not report them. `closed` is the one of the report, and `has_lock` says whether the report had a lock. `failures` is only for `run-tests`. Each has the fields of a fail in a checklist, the `test`, and `before`, which is true when it already failed at `base`. Such a failure gets no finding. `run-tests.sh` tells one test from another by the lines of the output that say that something failed, and when there is none, the whole command is one test.

**`findings`** has one entry per problem:

- `since` is the first commit that has the problem, or `null`. `introduced` is the run whose commits include it, `before` when the problem is older than the feature branch, or `unknown`.
- `origin` is the first that applies: `unknown` when `introduced` is; `fix` when the run that introduced it had received findings, which a problem from `before` never has; `missed` when the node that found it had already run on a commit that has the problem, for the same task or for the one that introduced it, and for `all`, for any task; and `new` in any other case.
- `sent_to` is `test` or `build`. `attempts` counts the runs that received the finding there and finished. `again` has the runs that found it again after it was closed, and `closings` every run that closed it.
- `status` is empty while the problem is open, `fixed`, or `withdrawn`. `status_run` is the run that closed it, never one of `test` or `build`, and never one that found it. Only `verify` and `review` can withdraw a finding.

**`questions`** has what only the user can decide: `number`, `task`, `kind` (`decision` from a report, `stopped` by a condition, or `lost` when a node gave no report three times), `reason`, `evidence`, `recommendation`, `at`, and the user's `answer`, which is `null` while the task waits.

## Report of a node

An agent ends with one JSON object, in its file in `nodes/`. `receive.sh` takes it in: `report.sh` turns it into an entry of `runs`, and the lock, the closed findings, and the fails are recorded from it. `report.sh` refuses one from an agent that left a change in its worktree without a commit. `run-tests.sh` writes one too, with its `failures` and its `started_at`.

```json
{
  "task": 1,
  "round": 1,
  "node": "review",
  "result": "fail",
  "commit": "3f1c9a52b7d8e6f4a1b2c3d4e5f60718293a4b5c",
  "tokens": null,
  "checklist": [
    { "item": "file-src/labels.js", "result": "pass", "evidence": "src/labels.js:1-30 only reads labels." },
    {
      "item": "requirement-1",
      "result": "fail",
      "problem": "A space after the comma stays in the label.",
      "evidence": "`labels \"a, b\"` prints `[ b]`.",
      "breaks": "requirement-1",
      "place": "src/labels.js:12",
      "harm": "The label is not found, so the issue is skipped.",
      "since": "3f1c9a52b7d8e6f4a1b2c3d4e5f60718293a4b5c",
      "send_to": "build",
      "known": null
    },
    { "item": "principle-P7", "result": "not applicable", "evidence": "The design calls for no pattern." }
  ],
  "closed": [],
  "departures": [],
  "extra_files": [],
  "missing": [],
  "question": null,
  "lock": null
}
```

- `tokens` is the only field that the agent does not know. Claude Code says it after the agent ends, and `tokens.sh` records it, before or after the report is taken in.
- `result` is `done` or `decision` for `test` and `build`, and `pass`, `fail`, or `decision` for the others. `pass` and `done` have no fail in the checklist. `commit` is the last one of the branch: the one that the node made, or the one that it checked.
- `checklist` answers each item once, in any order, and no other. With a `decision`, items can be missing, since the work stopped. `result` is `pass`, `fail`, or `not applicable`, always with `evidence`. A `fail` also says the `problem` in one sentence, what it `breaks`, as an item or as a rule in words, the `place`, the `harm`, the commit `since` when the problem exists or `null`, the node to `send_to`, and the number of the finding when it is `known`, which means that the agent received it.
- `closed` is only for `verify` and `review`: the `finding`, its `status`, and its `evidence`, for each finding received that is no longer a problem. Each finding received is either closed or the `known` one of a fail.
- `departures` has `what` changed from the design and `why`. `extra_files` has the paths that the brief did not name. `missing` has `what` the brief did not say and `where` the agent found it.
- `question` is `null` unless `result` is `decision`. Then it has the `reason`, the `evidence`, and the `recommendation`.
- `lock` is only for `test`, and is the lock file below. The first `test` of a task always has one. Later, it is `null` when no locked test changed.

## Lock file

`receive.sh` passes the `lock` of a test report to `lock.sh`, which adds the hashes and records it. Its `commit` is the one of the report. The manual checks are the lines that start with `Check:` in the message of the commit.

```json
{
  "commit": "7c6b5a493827160f5e4d3c2b1a09f8e7d6c5b4a3",
  "command": "npm test -- labels",
  "files": ["tests/labels.test.js"],
  "reason": "The test expected 10 characters.",
  "supported_by": "requirement-2",
  "corrections": [
    { "what": "tests/labels.test.js:20", "old": "10 characters", "new": "8 characters" }
  ]
}
```

In the first lock of a task that names no file locked before, `reason` and `supported_by` are `null` and `corrections` is empty. A later lock:

- names only the files that it adds or changes. One that the commit deleted is locked as deleted, with a `null` hash.
- repeats in the commit's message every manual check that is still valid. One that changed or left is the `old` of a correction.

## Finding file

`findings.sh add` reads it and takes the rest from the fail in that run. `receive.sh` calls it through `record-fail.sh`, which also records with the same number the other fails of the run that are the same problem. With a `number`, or when the report says that the problem is `known`, the fail is a problem that is still there, that came back, or that another node also found in this round.

```json
{ "run": 4, "item": "requirement-1", "number": null }
```

For a failure of `run-tests`, `item` is its position, as in `failure-1`.

## Answer of next.sh

```json
{
  "task": 1,
  "do": "start",
  "round": 2,
  "nodes": [
    {
      "node": "build",
      "agent": "Issue 41, task 1, build, round 2",
      "findings": [1],
      "prompt": "Read I:/repo/.worktrees/build-41/nodes/1-2-build.md and do what it says."
    }
  ],
  "reason": null,
  "question": null
}
```

`do` says what the session does:

- `start`: start each of the `nodes`, with its `agent`, exactly as it is, as the description. It receives only the `prompt`, which names the file that `prompt.sh` wrote for it.
- `run-tests`: call `run-tests.sh`, in the background when the suite takes long.
- `wait`: an agent is still running, or the tests are.
- `ask`: show the user the `question`, by its number in the record, with its `reason`. `answer.sh` records the answer.
- `passed`: the task can join, or the pull request can open.

A round goes to `test` first for a finding sent there, and for wrong behavior, which is what `verify` finds and what `review` says that breaks a requirement or a scenario, since no test covers it yet. `verify` and `review` each receive the open findings that they found, and `review` the rest.

## tasks.md

```markdown
# Tasks of issue 41

- [x] 1. Read the labels
- [ ] 2. Print the labels (building)
- [ ] 3. Sort the labels
```

A checkbox is marked when the task's state is `joined`, or, in an issue with a single task, when `all` is `passed`. A task in progress has its step: `testing`, `building`, `running tests`, `verifying and reviewing`, `joining`, `solving a conflict`, or `waiting for the user`. No one edits this file.

## build.md

The sections are always these, in this order. One with nothing to show says `None.`, so that it is not taken for a missing one.

```markdown
# Build of issue 41

<The state of the run, in one line: in progress, passed, or not finished, with the reason.>

## How well the loop worked

| Task | Round | Nodes | Found | Introduced by a fix | Missed earlier | Unknown origin | New |
|---|---|---|---|---|---|---|---|
| 1 | 1 | test, build, run-tests, verify, review | 2 | 0 | 0 | 0 | 2 |

- **Task 1:** 2 of the 3 problems that existed in round 1 were found in it.

## Run

<The feature branch, where it started, the pull request, the start, and the end.>

## Definition of done

<Each item, with its result and evidence.>

## Findings

<Each finding, with every field.>

## Locked tests

<Each lock, with its commit, its files and their hashes, and its manual checks.>

## Corrected tests

<Each correction, with the old and the new expectation, the reason, and the requirement.>

## Departures from the design

## Missing from the briefs

## Tests that already failed

## Questions to the user

## Runs

<Each run, with its task, round, node, result, commit, tokens, and answered checklist.>
```

When the repository has no architecture tests, **Definition of done** says that the architecture was not checked.

## What the loop expects from Claude Code

The loop depends on this behavior of hooks that the plugin declares, tested on 2026-12-10 with Claude Code 2.1.340 on the command line and in the desktop app:

- `Stop` receives in `session_id` the same identifier that commands see in `CLAUDE_CODE_SESSION_ID`, and `PreToolUse` receives it inside agents too. It stays the same after the session is resumed or summarized.
- `Stop` runs while agents work in the background, and lists each one in `background_tasks` with its identifier, its description, and its status. An agent leaves the list when it ends.
- `Stop` can block with a reason, and Claude goes on from it.

Two things do not work, so the hooks are not declared in the skill: a `Stop` hook declared there is gone after the session is resumed, and a `PreToolUse` one never runs.
