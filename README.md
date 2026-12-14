# Agentic SDLC

In this first version, the skills run the flow on demand, using GitHub's tools or web interface. Labels and GitHub's issue types drive the flow instead of project fields, so each repository needs as little setup as possible.

## Installation

The harness is a Claude Code plugin. The skills always work in the GitHub repository of the folder where Claude Code is open.

To install it on the machine (`user` scope, for every project):

```
claude plugin marketplace add Irauan/agentic-sdlc
claude plugin install agentic-sdlc@agentic-sdlc
```

To install it in a single project, run the install inside it with `--scope project`; the plugin is registered in the project's `.claude/settings.json`:

```
claude plugin install agentic-sdlc@agentic-sdlc --scope project
```

To test from a local clone, use the folder's path instead of `Irauan/agentic-sdlc`. The skills appear as `agentic-sdlc:setup`, `agentic-sdlc:backlog-intake`, `agentic-sdlc:backlog-refine`, `agentic-sdlc:build-plan`, `agentic-sdlc:build-loop` and `agentic-sdlc:architecture`.

## Requirements

Specifications and plans are attached to issues as [issue artifacts](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/using-artifacts-with-issues), which are in public preview. They need [GitHub CLI](https://cli.github.com) 2.103.0 or later and do not work on GitHub Enterprise Server. With an older version, intake, refinement, the plan and the build loop stop before writing anything to GitHub.

The repository also needs the [issue types](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/managing-issue-types) `Feature` and `Bug`, which record each issue's playbook. Without both, intake stops before writing anything to GitHub.

## Set up a repository

When adopting the plugin in a repository, run [Setup](skills/setup/SKILL.md) in its folder. The skill applies the configuration the plugin needs, in steps that only add what is missing. It first reports whether the GitHub CLI is recent enough and, if not, how to upgrade it, and whether the repository has the issue types `Feature` and `Bug`. Then it shows the required labels that are missing and, with a single approval, creates them all, without deleting, renaming or changing existing ones. It also reports whether the repository has a recorded architecture and, if not, that [Define the architecture](#define-the-architecture) can create one; it creates nothing for it. It can be run again after a plugin update.

Versions before 0.14.0 recorded the playbook in the labels `playbook:feature` and `playbook:bug`. After updating, run Setup again in each repository that has them. It shows which open and closed issues will get a type from their label, asks about the ones whose label and type disagree and, after one approval, sets the types, verifies them and deletes the two labels. Until then, an issue with a label but no type cannot move to `backlog:refined` or be planned.

Versions before 0.18.0 had a design step in the backlog lane, which wrote `design.md` and set `backlog:designed`. It is now [Plan](#plan), the first step of the build lane. After updating, run Setup again in each repository that has `backlog:designed`. After one approval, it moves those issues to `lane:build` with `build:planned`, renames their `design.md` to `plan.md`, keeping its history, verifies them and deletes the label. These two migrations are the only steps that change or delete something.

The plugin keeps itself up to date. A `SessionStart` hook refreshes the `agentic-sdlc` marketplace from GitHub and runs `claude plugin update agentic-sdlc@agentic-sdlc` at the start of every new session. When a newer version is installed, the agent tells you to run `/reload-plugins` (or restart Claude Code), because the session that started still runs the old version. Offline or on error, the session simply keeps the installed version. The hook needs `bash`, `jq` and the `claude` CLI on the `PATH`. Installs older than 0.8.0 do not have the hook: update them once by hand with `claude plugin marketplace update agentic-sdlc` and `claude plugin update agentic-sdlc@agentic-sdlc`. An update only happens when the plugin version changes (see [Version](#version)).

## Worktrees

The plugin installs a `WorktreeCreate` hook that creates session worktrees in `<repo>/.worktrees/<name>`, on a branch `<name>` with no prefix, from the remote's default branch. It also adds `.worktrees/` to the repository's `.git/info/exclude`, with no commit needed. The hook needs `bash`, `git` and `jq`. It does not run with `claude --worktree --tmux`, nor for worktrees created by terminal commands, and it does not delete the branch when the worktree is removed.

## Labels

The label scheme (lanes and states per lane) is in [docs/labels.md](docs/labels.md), and the playbooks, with the issue type that records each one, in [docs/playbooks.md](docs/playbooks.md). The rules the skills share for working with issues are in [docs/github-issues.md](docs/github-issues.md).

## Language

Every artifact (issues, comments, pull requests, commits, code, skills and docs) is written in English, even when the chat is in another language, as [docs/language.md](docs/language.md) describes. Chat replies follow the user's language.

In every stage the agent works as a partner, not an interviewer, as [docs/partnership.md](docs/partnership.md) describes: it studies the repository before asking, recommends an answer for each decision that is yours, raises all open points at once, challenges answers that conflict, and starts each preview with its understanding of what is being built.

## Git

Every repository that uses the Agentic SDLC follows the commit and branch conventions in [docs/git.md](docs/git.md).

## Version

The plugin version follows semantic versioning, as described in [docs/versioning.md](docs/versioning.md).

## Define the architecture

Use [Architecture](skills/architecture/SKILL.md) to define the repository's architecture with you, or to revise the one it has. It starts from what the product is for and who uses it, read from the business documents, such as the README's opening, and asks what they leave open before proposing anything. Then it decides the stack, the structure and the other items the project needs in rounds of proposals based on best practices, and after your approval it records them, in the [format](docs/architecture-format.md), as `ARCHITECTURE.md` in the root, detail files in `docs/architecture/` and decision records in `docs/adr/`, linked from `AGENTS.md`, in a pull request. Ask it to "document what exists" to record the architecture of the code the repository already has. The plan and the build loop find the architecture through that link and follow it.

## Capture ideas

Use [Backlog intake](skills/backlog-intake/SKILL.md) with ideas written or dictated in the chat, or with a raw issue already open in `lane:backlog` with `backlog:draft` (for example, created in GitHub's web interface). The skill splits the ideas by subject, writes a title and body for each, assigns the playbook, recorded as the issue type, and areas (`area:`) and looks for issues that already cover each subject, reading their specifications too. It drafts a specification for each subject and judges it against [Ready](docs/definition-of-ready.md). A subject that does not meet Ready is captured right away, without a preview or approval: the skill states what it understood in one line and creates the issue in `lane:backlog` with `backlog:intake`, its body ending in **Missing for Ready**, which lists the gaps without asking about them. A subject that meets Ready gets its `spec.md` and goes to `backlog:refined` only after you approve its requirements and acceptance scenarios; if you decline them, it is captured in `backlog:intake` instead. Each write is verified on GitHub. Duplicate subjects are not created; the skill points to the existing issue and, if the new report brings context it does not have yet, adds that context: in a section at the end of the body if the issue is still in `backlog:draft` or `backlog:intake`, or in a comment if it has already been refined or is in another lane.

With a raw issue, one subject stays in the issue itself, which moves from `backlog:draft` to `backlog:intake`, or to `backlog:refined` when it meets Ready, and the others become new issues, listed in a comment on the original. If every subject is a duplicate, the issue gets `duplicate` and is closed as a duplicate. If information is missing to split the subjects or choose the playbook and areas, the question goes in a comment and the issue stays in `backlog:draft` with the `question` label, which whoever answers should remove. An issue never returns to `backlog:draft`.

For captures, splitting by size and questions about the content are left to refinement, which pulls issues in `backlog:intake`.

## Refine

Use [Backlog refine](skills/backlog-refine/SKILL.md) with an open issue in `lane:backlog` with `backlog:intake`, giving its number or link. Refinement handles one issue at a time; without one, the skill lists the issues that are ready and asks which to refine. Intake records the idea; refinement turns it into a functional specification: what needs to be done and how to know it is right, without deciding how to build it. The skill reads the issue, its discussion and the code of the areas it names, fills what the repository settles, recommends answers for what is still missing and attaches the specification to the issue as `spec.md`, in the [refined format](docs/refinement.md): the story (**As a** / **I want** / **so that**), context, scope, what is out of scope, a short numbered list of requirements, **WHEN**/**THEN** acceptance scenarios where they add something to a requirement and, for bugs, at least one scenario and the reproduction. `spec.md` is self-contained: the next steps take only it as the specification. The issue's body keeps the original idea, and refining again updates the same document, whose earlier versions stay in its history. The preview shows what from the intake was left out, for your approval, and each item of the definition of ready with the part of the specification that meets it.

The plugin installs a `PreToolUse` hook that checks the structure of `spec.md` with [check-refined.sh](scripts/check-refined.sh) before any `gh issue edit` command that adds `backlog:refined`. The issue's type decides which sections are required. If the type is neither `Feature` nor `Bug`, or the document is missing or repeated, or lacks something such as a required section, a scenario's **WHEN**, **THEN** or requirement number, or a bug's scenario, the hook blocks the command and comments the problems on the issue. It also blocks a command that adds the label to more than one issue, or that does not have the issue number right after `edit`, because it checks one issue per command, or that also changes the type, because it would check the old one. It skips closed issues, because the closed parent of a split gets no `spec.md`. It only covers `gh` commands run by Claude Code; a label added in GitHub's web interface does not go through it. To test the scripts, run `bash scripts/test-check-refined.sh` and `bash scripts/test-refined-gate.sh`.

After approval, the issue moves from `backlog:intake` to `backlog:refined`. Each refined issue is a single story, the unit of value and acceptance ([definition](docs/refinement.md#story)). If the issue holds more than one story, the skill splits it into sub-issues that start in `backlog:refined`, each with its own specification, and closes the original. If a question stays unanswered, it goes in a comment and the issue stays in `backlog:intake` with the `question` label, which whoever answers should remove.

## Plan

Use [Build plan](skills/build-plan/SKILL.md) with an open issue in `lane:backlog` with `backlog:refined`, giving its number or link; without one, the skill lists the issues that are ready and asks which to plan. The [build loop](#build) also runs it first when you ask it to build a refined issue. It studies the code the story touches, recommends one technical approach and breaks the story into ordered tasks, each with how to verify it. The depth follows the work: a small change gets a few lines and can have a single task.

The plan is the first part of the build loop and has no approval of its own: you approve the build, whose preview shows the tasks. The skill attaches the approach and the tasks to the issue as `plan.md`, in the [plan format](docs/plan.md), and moves the issue from `lane:backlog` with `backlog:refined` to `lane:build` with `build:planned`, where it waits for the [build loop](#build). Before writing, the skill corrects what [check-plan.sh](scripts/check-plan.sh) names, such as a requirement that no task completes, and any [engineering principle](docs/engineering-principles.md) that the plan breaks, until nothing is left. It asks you only for decisions that are yours. The specification stays unchanged. If it turns out to be wrong, contradictory, impossible to build or more than one story, the skill proposes returning the issue to `backlog:intake`, with a comment that explains the problem, so refinement can fix it. If a question stays unanswered, it goes in a comment and the issue stays in `backlog:refined` with the `question` label, which whoever answers should remove.

## Build

Use [Build loop](skills/build-loop/SKILL.md) with an open issue in `lane:build` with `build:planned`, or in `lane:backlog` with `backlog:refined`, which it [plans](#plan) first, giving its number or link; without one, the skill lists the issues that are ready and asks which to build. It shows the story, the plan with its approach and tasks, and the branch, and after a single approval it works on its own until the pull request is open. An issue planned before version 0.15.0 has to be planned again first, because its tasks do not say enough to be built alone.

Each task of `plan.md` goes through four nodes, each done by a new agent that does not know how the others reasoned: **test** writes the tests from the specification, which are then locked, **build** makes them pass, and **verify**, which uses the product as the user would, and **review**, which reads the change, run at the same time. A script runs the tests between them. What they find goes back to test or build, in a new round, until a script gives the PASS. Up to three tasks run at once, each in its own worktree, and join the feature branch when they pass. The whole issue is then tested, verified and reviewed once more, and only its PASS opens the pull request. [docs/definition-of-done.md](docs/definition-of-done.md) says what done means.

You are asked only when the specification would have to change, when something that the plan does not have is hard to revert or alters the architecture, or when the loop stops improving. Then you can let it go on, return the issue to refinement or to the plan, or end the run. An interrupted run continues from its last step when you use the skill on the issue again.

During a run, `.worktrees/build-<issue>/tasks.md` shows the progress and `build.md` the record, with every round, finding and correction. Both are attached to the issue when the run ends. [docs/build.md](docs/build.md) describes them and the data behind them, and [docs/labels.md](docs/labels.md#build-lane) the labels of the lane.

The plugin installs two hooks for this stage, which do nothing in a session without a run. A `Stop` hook keeps the session going while there is something to do, and a `PreToolUse` one blocks `gh pr create` until the whole issue passes. Verification uses Playwright for screens, which it installs in the folder of the run when the repository does not have it. To test the scripts, run `bash scripts/test.sh`, which runs every `scripts/test-*.sh` at the same time.
