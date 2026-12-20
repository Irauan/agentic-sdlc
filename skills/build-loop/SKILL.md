---
name: build-loop
description: Build one GitHub issue in build:planned, or in backlog:refined after planning it with build-plan, named by the user or chosen from a list, until it meets the definition of done, and open its pull request. New agents write the tests, build, verify, and review each task in rounds, and the user is asked only for decisions that are theirs. It also continues an issue in lane:build. Show one preview and wait for approval before starting.
disable-model-invocation: true
---

# Build loop

Follow [docs/github-issues.md](../../docs/github-issues.md) for the repository, tools, documents, labels, and writes, and [docs/partnership.md](../../docs/partnership.md) for how you work with the user.

Scripts run the loop, and you obey them: they keep the state, give each agent its work, run the tests, decide the verdict, and say what comes next. You start the agents, judge what a script asks you to judge, and talk to the user. Do not test, build, verify, or review anything yourself, and do not read an agent's work to second-guess it.

The scripts are in `scripts/build/` of this plugin, two folders above this skill's base directory. Call them by their absolute path, from the repository, as in `bash "<plugin>/scripts/build/next.sh" 41 2`. Below, `<issue>` is the number of the issue, and `<task>` the number of a task or `all` for the whole issue. [docs/build.md](../../docs/build.md) describes the data that they keep, which you need only when something looks wrong.

## Input

An issue can be built when it is open, has the type `Feature` or `Bug`, a `spec.md`, no `question` label, and no open pull request that closes it, and one of these:

- It is in `lane:backlog` with `backlog:refined` as its sole `backlog:` label. It has no plan yet: see [Plan first](#plan-first).
- It is in `lane:build` with `build:planned`, and has a `plan.md`.
- It is in `lane:build` with another state or none, from a run that was interrupted or ended early, and has a `plan.md`. See [Continue a run](#continue-a-run).

Build the one the user names by number or link. If the user names none, list the issues that meet those conditions, each with its number, title, playbook, lane, and state, and ask which one to build; do not pick one yourself. If the named issue does not qualify, say why, change nothing, and stop. If its type is missing, or it was never refined, say which skill comes first. If it is in `backlog:designed` or has a `design.md`, it was planned before version 0.18.0: say to run [setup](../setup/SKILL.md), which moves it to the build lane, change nothing, and stop.

Save its two documents in a temporary folder and check them with `bash "<plugin>/scripts/check-plan.sh" <spec file> <plan file>`. If it names a problem, the issue has to be planned again, as happens with one planned before version 0.15.0: say so, with what the script said, change nothing, and stop.

## Plan first

An issue in `backlog:refined` is planned before it is built: the plan is the first part of the loop. Follow [build-plan](../build-plan/SKILL.md) for it, which writes the plan without asking for approval. If the plan ends in a question or returns the issue to refinement, report that as build-plan says and stop. Once it is planned, the issue is in `build:planned`: check its documents as [Input](#input) says and go on to the [Preview](#preview), the only approval of the run.

## Preview

Read the two documents. Show:

- Your understanding of the story, in a few lines.
- The plan: the approach of its **Design** section in a few lines, with each rejected alternative in one line.
- The tasks, each with its number, its name, its files, and what it needs.
- The feature branch. It is `<type>/<issue>-<short description>`, as [docs/git.md](../../docs/git.md) describes, with `feat` for a `Feature` and `fix` for a `Bug`. If the issue already has a branch with its number, here or on the remote, it keeps that one.
- How many tasks run at once: three, or fewer if the user asked. Suggest one when the test suite or the product uses a fixed port or a shared database, since copies of it would collide.
- What the approval starts: agents that write and commit code on their own until the pull request opens, and a feature branch that is pushed.
- Which needed labels are missing from the repository.

Ask for approval, and change nothing until it comes, on the machine or on GitHub, even if the first request asked you to build.

## Start

After the approval, reread the issue. If its documents, type, or labels changed, show the preview again. Then fetch, so that the work starts from the current default branch, create the approved missing labels, and run in order:

```
bash "<plugin>/scripts/build/start.sh" <issue> <spec file> <plan file> <feature branch> [slots]
bash "<plugin>/scripts/build/brief.sh" <issue>
bash "<plugin>/scripts/build/worktree.sh" <issue> all
git push -u origin <feature branch>
```

Then go to the loop. From here on, the run belongs to this session, and a hook keeps the session going: when your turn ends with something left to do, it says what.

## Task list

The session's task list, which the user follows, is the run's tasks, and nothing else. Set it when the run starts or resumes, from `tasks.md`: one item for each task, as `<task>. <name>`, then `Check the whole issue` and `Open the pull request`. A task that already joined is done. If the list would pass twelve items, put the last tasks in one item. The task that runs is in progress; when more than one runs, the one that started first. Mark a task done when it joins, and change nothing for a task that stops for the user. Keep the list in the same message as a script or an agent, never in a message of its own.

## Loop

`next.sh <issue> <task>` says what a task does next. An issue with a single task has only `all`. With more tasks, `slots.sh <issue>` prints the ones that can start now, which can be none. Ask it at the start, and whenever a task joins or stops for the user, and call `next.sh` for each one that it prints. Call `next.sh <issue> all` after the last one joins, to check the whole issue.

Do what the `do` of the answer says:

- **`start`:** start one new agent for each of the `nodes`, all in the same message, in the background. Its description is the `agent`, exactly as it is, since the hook finds it by that name. Its prompt is the `prompt`, exactly as it is and with nothing added, so that no agent knows how another one reasoned. Its type is `agentic-sdlc:build-node`, which loads only the tools that a node needs, never a fork of this session, and it gets no worktree of its own. Only when a `verify` needs a screen behind the user's own sign-in, use a general-purpose agent, which can reach their Chrome, and one at a time.
- **`run-tests`:** run `run-tests.sh <issue> <task>`, in the background, and then `next.sh <issue> <task>`, whether the tests passed or not.
- **`wait`:** do nothing for this task. End the turn if there is nothing else to do; you are called when an agent ends.
- **`passed`:** run `join.sh <issue> <task>`. If it fails because of a conflict, call `next.sh <issue> <task>`, which sends the task back to build. When the task is `all`, the work is done: go to [Pull request](#pull-request), and do not join it.
- **`ask`:** go to [Questions](#questions).

When an agent ends, run `receive.sh <issue> <task> <node>`. It records everything that the report says and prints the next answer. Two things can happen instead:

- It refuses the report and says why. Send that to the same agent with SendMessage, for it to correct the report, and run the script again when it ends.
- It shows a fail next to a finding that another node recorded in the same round. Read both. They are the same problem when one fix would solve both. Record the fail as the script says.

Claude Code says how many tokens an agent used in a notification that comes after the agent's message. Record the numbers that you received, in the same command as the next script that you run, with `tokens.sh "<agent>" <tokens>`, which takes as many pairs as you have. Do it before the pull request too.

If an agent ended without a report, run `next.sh <issue> <task> lost <node>`, which starts another.

When a script fails for a reason that these steps do not cover, read what it says and correct the cause. Never edit `build.json`, `build.md`, `tasks.md`, or a locked test, and never get past a check of a script in another way.

While agents work, tell the user only what changes for them: a task that joined, a task that went back and why in one line, and a question.

## Questions

A task stopped, and the others go on. Show the user the question right away, from the record: which task it is, the reason, the evidence, and the recommendation, with the number of open findings when the loop stopped it. Say what each answer leads to. Do not answer for the user, and do not stop the agents that are running. Keep doing the rest of the loop, and end the turn when only the answer is missing.

- **The user decides:** record it with `answer.sh <issue> <question> "<answer>"`, and call `next.sh` for the task. The agents receive the answer.
- **The loop was stopped, and the user lets it go on:** the same. Every count starts again.
- **The specification or the plan is wrong:** go to [Return](#return).
- **The user cannot decide now:** let the running tasks finish and join. Then post the question on the issue as a comment, add `question`, and verify both. Keep the lane and the state, and leave the question without an answer in the record. The issue is skipped until someone answers and removes the label.
- **The user ends the run:** go to [End a run](#end-a-run).

## Pull request

When `next.sh <issue> all` says `passed`, write a summary of what was built, for someone who did not follow the run: what the user can do now and how, in a few lines, in a temporary file. Then run `pull-request.sh <issue> "<title>" <summary file>`, with a title in the format of a commit message, as [docs/git.md](../../docs/git.md) describes, since the pull request is squashed into the default branch.

The script pushes the branch, opens the pull request with the corrected tests and the departures, ends the run, and sends `tasks.md` and `build.md` to the issue. If it says that the branch conflicts with the default one, the work goes back to build: go on with the loop. If it opened the pull request and then failed to send the documents, run `send.sh <issue>` again.

Never open the pull request in another way, and never merge it.

## Return

When the specification or the plan is wrong, recommend returning the issue, and say where to: `backlog:intake` for the specification, or `backlog:refined` for the plan. Show the exact comment that explains the problem and what the next step needs to settle, and wait for the user's approval. Then:

1. Post the comment, and verify it.
2. Wait for the agents that are running, or stop them if the user prefers.
3. Run `end.sh <issue> returned <backlog:intake or backlog:refined>`, `state.sh <issue>`, and `send.sh <issue>`.
4. Verify the labels, that `spec.md` and `plan.md` did not change, and that the issue is open.

The branch is kept. [Backlog refine](../backlog-refine/SKILL.md) or [build plan](../build-plan/SKILL.md) can then pull the issue, and a later run starts again on the same branch.

## End a run

When the user ends the run, stop its agents, run `end.sh <issue> stopped` and `send.sh <issue>`, and say what is done, what is not, and which branch has it. The issue stays in `lane:build`, and can be started again.

## Continue a run

For an issue in `lane:build` that is not in `build:planned`, look for `.worktrees/build-<issue>/build.json` in the main checkout.

- **It is there, and its `ended` is `null`:** before asking for approval, show its `tasks.md`, when the record was last updated, which is `updated_at`, and which session it belongs to. Warn that the other session may still be running it, and that two would damage each other's work. After the approval, run `resume.sh <issue>`, set the [task list](#task-list), and do what it prints. Do not run the commands of [Start](#start).
- **It is not there, or it ended:** say so, and that the tasks go through every step again from the first one, on the branch that is on the remote, so what is already right passes without being built again. Show the [Preview](#preview), and [start](#start) with that branch after the approval.

## Report

At the end, say how the run ended, with the link of the pull request or of the issue. Then, in a few lines and from `build.md`: how many rounds and findings there were, what was corrected in the tests, the departures from the plan, what the briefs were missing, how many tokens the agents used, and whether the documents and labels were verified.
