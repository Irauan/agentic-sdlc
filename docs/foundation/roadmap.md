# Roadmap

Everything the repository has today is rewritten, each piece through evals; the current skills serve only as reference.

0. **Foundation documents**: these.
1. **Set up evals**: run `claude plugin eval` and test the [known gaps](evals.md#known-gaps-to-confirm-in-practice) with a simple case. Delivered: the [runner](../../evals/runner.py) for the [model and effort search](evals.md#the-search).
   Once evals run, test an index in `AGENTS.md` that says when to read each document, like a skill's description says when to load it. It goes in only with an eval that shows it helps.
   Before onboard copies them into projects, evaluate the convention templates, [`git.md`](../../templates/git.md) and [`versioning.md`](../../templates/versioning.md), since `AGENTS.md` turns them into instructions. Most checks are deterministic: the commit header and the branch name against their patterns, and the version bumped when what is delivered changes. The baseline runs without the template; if the model already follows a convention, that part of the template shrinks or goes ([principle 2](principles.md#2-the-least-instruction-that-works)).
2. **Memory**, delivered: the folder and format of the harness's [memory](../../templates/memory.md), and a hook that keeps every session's raw transcript, so later stages derive from it. Recording decisions comes with the spec, under eval, and session notes with the retrospective.
3. **Spec**, with the breakdown, as [Spec](spec.md) describes. Grouping requests into a story or epic is an optional layer of the breakdown; its eval tests whether slicing with "for whom and why" beats slicing from the Goal alone.
4. **Plan**. One of its cases: a change of one or two files with an obvious approach gets no plan.
5. **Build loop**: the orchestrator, the test, build and verify workers, and test locking.
6. **Regression, pull request and code review**.
7. **Ship**.
8. **Retrospective**.
9. **Onboard**: built from the conversation that produced these documents, taken as a use case to analyze and generalize ([Onboarding](onboarding.md)).
10. **Architecture**, drawing on the current architecture skill and recording only what departs from best practice.
11. **Monitoring**, optional per project.
