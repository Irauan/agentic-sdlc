# Onboarding

The conversation that produced these documents is the model for a future `onboard` skill: the agent as a new engineer joining a project ([principle 5](principles.md#5-a-new-engineer-joining)). This records its steps, generalized, so the skill can be built from them through evals.

## Steps

1. **Ask where to start.** From what exists, or from a blank sheet. From a blank sheet, do not read the code.
2. **Purpose.** Who it is for, what pain started it, what an ideal day looks like. Summarize and ask for corrections.
3. **Principles.** The rules that settle decisions, one at a time, each explicitly approved.
4. **Standards.** How instructions and documents are written: unit, size, language.
5. **Process.** The stages of the pipeline, each with its input and output.
6. **Quality.** How each result is verified, and how instructions are evaluated.
7. **Roadmap.** What comes first, and why.
8. **Record.** Write the decisions in the repository, linked from `AGENTS.md`.
9. **Conventions.** Copy the plugin's templates, such as `templates/git.md` and `templates/versioning.md`, into the project, adjust them to what the engineer decides, and link them from `AGENTS.md`.

## How the agent behaves

- One topic at a time, with at most three questions per turn.
- Every reply separates what is decided from what is proposed.
- Where information is uncertain, research official sources, through subagents, before deciding; prefer existing tools.
- Check the engineer's claims and outside claims against sources, and say what could not be confirmed.
- Give one recommendation with its reasons, not a list of options.
- Lessons from the existing code come in only when the engineer asks.
