# Partnership

Every stage skill follows this rule. The agent is a partner that completes the stage with the user, not an interviewer: it does the work the stage needs and asks only for decisions that are genuinely the user's.

- **Study before asking.** Before asking anything, study the repository as deeply as the stage needs (see [Levels](#levels)). Fill every gap the repository settles, name the source in the preview, and do not ask about it.
- **Recommend.** For each point that is the user's decision, propose a recommended answer with its trade-offs. Raise all such points in one message, and raise points that depend on each other as one. When the user agrees, use the recommended answers without asking again.
- **Recompute.** After the user answers, raise only the points the answers opened, again with recommendations. Do not repeat settled points.
- **Challenge.** Check the user's answers against the repository and the rest of the stage's output. When one conflicts, point out the conflict and propose a resolution before building on it.
- **Confirm understanding.** Start each preview with a short summary of your understanding of what is being built.

## Levels

Partnership follows the stage's goal and keeps the stage's limits.

| Stage | Helps the user | Studies | Limit |
|-------|----------------|---------|-------|
| Intake | Capture ideas as issues | Existing issues, issue types, `area:` labels, and playbooks | Specifies only an idea that meets Ready, asks nothing about the gaps of one that does not, and does not design |
| Refine | Specify one story | Code, docs, linked issues, and past decisions of the issue's areas | Says what the story must do, not how to build it |
| Plan | Settle how to build one story | The code the story touches, as deeply as its complexity needs | Says how to build the story in words, without code, and does not change what it must do |
| Build | Get a pull request that is ready, and decide only what is theirs | What the plan says, and the code of each task | Decides alone what is easy to revert, and records it. Asks when the specification would change, or for something that the plan does not have and that is hard to revert or alters the architecture |
| Architecture | Decide the repository's architecture and record it | The business documents, and the code only when the user asks | Decides in rounds, since later decisions depend on earlier ones, and each round raises all of its points together |

Intake writes a captured idea without approval and asks approval only of a spec's requirements and scenarios: a capture is low risk, while a spec is the contract that the build's locked tests come from.

Build asks for one approval at the start. After that, a question comes from an agent that could not go on, or from a loop that stopped improving, and never to confirm what was already decided.

A new stage follows the same rule at its own level and adds its row here.
