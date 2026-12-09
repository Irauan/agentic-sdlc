# Labels

The harness tracks work with labels instead of project fields, so a repository needs no setup beyond the labels themselves.

## Rules

- `lane:<lane>` names the item's lane. An issue has one lane label.
- States belong to a lane and use the lane name as prefix: `<lane>:<state>`. An issue has at most one state label of its lane.
- A state names the last step the issue completed. Each step pulls issues in its input state and, when done, replaces it with its own output state, which is the next step's input.
- `playbook:<playbook>` records the playbook chosen in triage. Playbooks are listed in [playbooks.md](playbooks.md).
- `area:<area>` names a part of the repository the item touches, such as a module or domain. An item can have several. The repository's `area:` labels are the list of areas, and each label's description says what it covers.
- `question` (GitHub's default label) marks an intake waiting for the answer to a triage question. Triage skips it until whoever answers removes the label.
- An issue never returns to `backlog:draft`.
- `duplicate` (GitHub's default label) marks an intake that triage closed as a duplicate of an existing issue.
- Create a missing label only with the user's approval. Preserve labels these rules do not cover.
- The [setup](../skills/setup/SKILL.md) skill creates the required labels in a repository at once.

## Backlog lane

| State | Meaning | Set by | Pulled by |
|-------|---------|--------|-----------|
| `backlog:draft` | Intake being edited; the one in-progress state | idea-intake on publish | The user, to release it |
| `backlog:intake` | Intake completed | idea-intake on release | intake-triage |
| `backlog:triaged` | Triage completed | intake-triage | The next step |

Every triage outcome except a pending question ends in `backlog:triaged`: the single item, each child of a split, the closed source of a split, and a closed duplicate.

## Required labels

Every repository needs these labels and the `playbook:` labels in [playbooks.md](playbooks.md). `area:` labels are specific to each repository.

| Label | Description | Color |
|-------|-------------|-------|
| `lane:backlog` | Issue in the backlog lane | `F9D0C4` |
| `backlog:draft` | Intake being edited | `BFD4F2` |
| `backlog:intake` | Intake completed; awaiting triage | `0E8A16` |
| `backlog:triaged` | Triage completed; awaiting next step | `5319E7` |
| `question` | Further information is requested | `D876E3` |
| `duplicate` | This issue or pull request already exists | `CFD3D7` |
