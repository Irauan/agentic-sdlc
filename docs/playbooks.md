# Playbooks

Intake gives each work item one playbook, which decides how the item is worked. The playbook is the issue's type on GitHub, read and set as [github-issues.md](github-issues.md#issue-types) describes. An issue with another type, such as `Task`, or with none has no playbook. Refinement uses it to pick the sections a refined issue needs, listed in [refinement.md](refinement.md#sections-by-playbook).

| Playbook | Issue type | Use for |
|----------|------------|---------|
| Feature | `Feature` | New behavior |
| Bug | `Bug` | A failure of existing expected behavior |
