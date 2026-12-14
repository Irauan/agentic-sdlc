# Definition of ready

An issue is refined when it meets every item below. The plugin's hook runs [check-refined.sh](../scripts/check-refined.sh) before `backlog:refined` is added: it blocks the label and comments on the issue when the structure is wrong, such as a missing section, a story without **As a**, **I want**, and **so that**, requirements that are not a numbered list, a scenario without **WHEN**, **THEN**, or the number of an existing requirement, a bug without a scenario, or more than 10 requirements. It skips closed issues, since the closed parent of a split gets no `spec.md`. It takes the playbook from the issue's type and reads `spec.md`, and also blocks the label when the type is neither `Feature` nor `Bug`, or when the document is missing or repeated. It checks structure only; the rest is judgment, shown with its evidence in the refinement preview.

- Every required section of its playbook is present.
- It is one story.
- It has at most 10 requirements; one with 8 to 10 is recommended for a split.
- Every requirement and scenario can be checked by observing the system, without relying on how it is built. A requirement without a scenario is clear enough to check from its own text.
- Every scenario adds something its requirement does not say.
- A bug has a scenario that fails on the current behavior and passes once it is fixed.
- No open question remains.
- Every relevant detail of the intake text and discussion, such as constraints, links, and examples, is in the specification or was dropped with the user's approval.
- No technical design is prescribed beyond constraints the user stated.
