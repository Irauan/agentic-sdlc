# Labels

The harness tracks work with labels instead of project fields, so a repository needs no setup beyond the labels themselves.

## Rules

- `lane:<lane>` names the item's lane. An issue has one lane label.
- States belong to a lane and use the lane name as prefix: `<lane>:<state>`. An issue has at most one state label of its lane.
- A state names the last step the issue completed. Each step pulls issues in its input state and, when done, replaces it with its own output state, which is the next step's input.
- `playbook:feature` or `playbook:bug` records the playbook chosen in triage.
- Create a missing label only with the user's approval. Preserve labels these rules do not cover.

## Backlog lane

| State | Meaning | Set by | Pulled by |
|-------|---------|--------|-----------|
| `backlog:draft` | Intake being edited; the one in-progress state | idea-intake on publish; intake-triage when it needs clarification | The user, to release it |
| `backlog:intake` | Intake completed | idea-intake on release | intake-triage |
| `backlog:triaged` | Triage completed | intake-triage | The next step |

Every triage outcome ends in `backlog:triaged`: the single item, each child of a split, and the closed source of a split.
