# Labels

The harness tracks work with labels instead of project fields, so a repository needs no setup beyond the labels themselves.

## Rules

- `lane:<lane>` names the item's lane. An issue has one lane label.
- States belong to a lane and use the lane name as prefix: `<lane>:<state>`. An issue has at most one state label of its lane.
- A skill that works in a lane uses the lane name as a prefix, followed by its action: `<lane>-<action>`, such as `backlog-refine`. A skill that belongs to no lane, such as `setup`, has no prefix.
- A state names the last step the issue completed. Each step pulls issues in its input state and, when done, replaces it with its own output state, which is the next step's input.
- `playbook:<playbook>` records the playbook chosen in intake. Playbooks are listed in [playbooks.md](playbooks.md).
- `area:<area>` names a part of the repository the item touches, such as a module or domain. An item can have several. The repository's `area:` labels are the list of areas, and each label's description says what it covers.
- `question` (GitHub's default label) marks an issue waiting for the answer to a question from the step that pulls it: intake for `backlog:draft`, refinement for `backlog:intake`, design for `backlog:refined`. That step skips the issue until whoever answers removes the label.
- An issue moves back only when design finds its specification wrong: it returns from `backlog:refined` to `backlog:intake`, for refinement to correct its `spec.md`. An issue never returns to `backlog:draft`.
- `duplicate` (GitHub's default label) marks an issue that intake closed as a duplicate of an existing issue.
- Create a missing label only with the user's approval. Preserve labels these rules do not cover.
- The [setup](../skills/setup/SKILL.md) skill creates the required labels in a repository at once.

## Backlog lane

| State | Meaning | Set by | Pulled by |
|-------|---------|--------|-----------|
| `backlog:draft` | Raw issue that has not been through intake | Whoever opens it, such as on GitHub | [backlog-intake](../skills/backlog-intake/SKILL.md) |
| `backlog:intake` | Intake completed: split by subject, with playbook and areas | backlog-intake | [backlog-refine](../skills/backlog-refine/SKILL.md) |
| `backlog:refined` | Refinement completed: `spec.md` is a functional specification in the [refined format](refinement.md) | backlog-refine | [backlog-design](../skills/backlog-design/SKILL.md) |
| `backlog:designed` | Design completed: `design.md` has the approach and tasks in the [design format](design.md) | backlog-design | The future implementation stage |

Every intake outcome except a pending question ends in `backlog:intake`: each item created or kept in the source, and a closed duplicate. Every refinement outcome except a pending question ends in `backlog:refined`: the refined issue, or each child of a split and its closed parent. Every design outcome except a pending question ends in `backlog:designed`, or in `backlog:intake` when the specification is wrong.

## Required labels

Every repository needs these labels and the `playbook:` labels in [playbooks.md](playbooks.md). `area:` labels are specific to each repository.

| Label | Description | Color |
|-------|-------------|-------|
| `lane:backlog` | Issue in the backlog lane | `F9D0C4` |
| `backlog:draft` | Not yet through intake | `BFD4F2` |
| `backlog:intake` | Intake completed; awaiting refinement | `0E8A16` |
| `backlog:refined` | Refinement completed; awaiting design | `5319E7` |
| `backlog:designed` | Design completed; awaiting implementation | `FBCA04` |
| `question` | Further information is requested | `D876E3` |
| `duplicate` | This issue or pull request already exists | `CFD3D7` |
