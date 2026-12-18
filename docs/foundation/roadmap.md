# Roadmap

Everything the repository has today is rewritten, each piece through evals; the current skills serve only as reference.

0. **Foundation documents**: these.
1. **Set up evals**: run `claude plugin eval` and test the [known gaps](evals.md#known-gaps-to-confirm-in-practice) with a simple case. Delivered: the [runner](../../evals/runner.py) for the [model and effort search](evals.md#the-search).
   Once evals run, test an index in `AGENTS.md` that says when to read each document, like a skill's description says when to load it. It goes in only with an eval that shows it helps.
2. **Memory**, delivered: the folder and format of the harness's [memory](../../templates/memory.md), and a hook that keeps every session's raw transcript, so later stages derive from it. Recording decisions comes with the spec, under eval, and session notes with the retrospective.
3. **Spec**, with the breakdown.
4. **Plan**.
5. **Build loop**: the orchestrator, the test, build and verify workers, and test locking.
6. **Regression, pull request and code review**.
7. **Ship**.
8. **Retrospective**.
9. **Onboard**: built from the conversation that produced these documents, taken as a use case to analyze and generalize ([Onboarding](onboarding.md)).
10. **Architecture**, drawing on the current architecture skill and recording only what departs from best practice.
11. **Monitoring**, optional per project.
