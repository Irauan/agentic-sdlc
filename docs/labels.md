# Labels

The harness tracks work with labels instead of project fields, and records each issue's [playbook](playbooks.md) in its GitHub issue type, so a repository needs no setup beyond the labels and the types `Feature` and `Bug`.

## Rules

- `lane:<lane>` names the item's lane. An issue has one lane label.
- States belong to a lane and use the lane name as prefix: `<lane>:<state>`. An issue has at most one state label of its lane.
- A skill that works in a lane uses the lane name as a prefix, followed by its action: `<lane>-<action>`, such as `backlog-refine`, `build-plan`, or `build-loop`. A skill that belongs to no lane, such as `setup`, has no prefix.
- A state names the last step the issue completed. Each step pulls issues in its input state and, when done, replaces it with its own output state, which is the next step's input.
- `area:<area>` names a part of the repository the item touches, such as a module or domain. An item can have several. The repository's `area:` labels are the list of areas, and each label's description says what it covers.
- `question` (GitHub's default label) marks an issue waiting for the answer to a question from the step that pulls it: intake for `backlog:draft`, refinement for `backlog:intake`, the plan for `backlog:refined`, and the build loop for an issue in `lane:build`. That step skips the issue until whoever answers removes the label.
- An issue moves back only when a later step finds it planned wrong, with a comment that explains the problem. One with a wrong specification returns to `backlog:intake`, for refinement to correct its `spec.md`: from `backlog:refined`, or from `lane:build`. One with a wrong plan returns from `lane:build` to `backlog:refined`, for the plan to correct its `plan.md`. An issue never returns to `backlog:draft`.
- An issue that returns from `lane:build` leaves that lane and its state for `lane:backlog` and one of the states above. Its branch is kept.
- `duplicate` (GitHub's default label) marks an issue that intake closed as a duplicate of an existing issue.
- Create a missing label only with the user's approval. Preserve labels these rules do not cover.
- The [setup](../skills/setup/SKILL.md) skill creates the required labels in a repository at once.

## Backlog lane

| State | Meaning | Set by | Pulled by |
|-------|---------|--------|-----------|
| `backlog:draft` | Raw issue that has not been through intake | Whoever opens it, such as on GitHub | [backlog-intake](../skills/backlog-intake/SKILL.md) |
| `backlog:intake` | Intake completed: split by subject, with its type and areas | backlog-intake | [backlog-refine](../skills/backlog-refine/SKILL.md) |
| `backlog:refined` | Refinement completed: `spec.md` is a functional specification in the [refined format](refinement.md) | backlog-intake or backlog-refine | [build-plan](../skills/build-plan/SKILL.md), alone or run by [build-loop](../skills/build-loop/SKILL.md) |

Every intake outcome except a pending question ends in `backlog:intake`: each item created or kept in the source, and a closed duplicate, except an item that meets Ready, which ends in `backlog:refined` once the user approves its requirements and scenarios. Every refinement outcome except a pending question ends in `backlog:refined`: the refined issue, or each child of a split and its closed parent. Every plan outcome except a pending question leaves the backlog lane for `lane:build` with `build:planned`, or ends in `backlog:intake` when the specification is wrong.

## Build lane

[build-plan](../skills/build-plan/SKILL.md) moves an issue from `backlog:refined` to this lane, in `build:planned`, as the first part of the build loop, without an approval of its own. [build-loop](../skills/build-loop/SKILL.md) pulls it from there when the user approves the start, and sets the other states. They cover the whole issue, and `tasks.md` shows each task.

| State | Meaning |
|-------|---------|
| `build:planned` | Plan completed: `plan.md` has the approach and tasks in the [plan format](plan.md); awaiting the build loop |
| No state | The tasks are being built, or the check of the whole issue sent work back |
| `build:implemented` | Every task joined the feature branch; the whole issue is being verified and reviewed |
| `build:reviewed` | The whole issue passed; its pull request opens |

## Required labels

Every repository needs these labels. `area:` labels are specific to each repository.

| Label | Description | Color |
|-------|-------------|-------|
| `lane:backlog` | Issue in the backlog lane | `F9D0C4` |
| `backlog:draft` | Not yet through intake | `BFD4F2` |
| `backlog:intake` | Intake completed; awaiting refinement | `0E8A16` |
| `backlog:refined` | Refinement completed; awaiting the plan | `5319E7` |
| `lane:build` | Issue in the build lane | `C5DEF5` |
| `build:planned` | Plan completed; awaiting the build loop | `FBCA04` |
| `build:implemented` | Every task built; the whole issue is being checked | `1D76DB` |
| `build:reviewed` | The whole issue passed; ready for its pull request | `0E8A16` |
| `question` | Further information is requested | `D876E3` |
| `duplicate` | This issue or pull request already exists | `CFD3D7` |
