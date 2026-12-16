# Roadmap

Everything the repository has today is rewritten, each piece through evals; the current skills serve only as reference.

0. **Foundation documents**: these.
1. **Set up evals**: run `claude plugin eval` and test the [known gaps](evals.md#known-gaps-to-confirm-in-practice) with a simple case, and build the runner that walks the [model and effort ladder](evals.md#model-and-effort).
   Once evals run, test an index in `AGENTS.md` that says when to read each document, like a skill's description says when to load it. It goes in only with an eval that shows it helps.
2. **Spec**, with the breakdown.
3. **Plan**.
4. **Build loop**: the orchestrator, the test, build and verify workers, and test locking.
5. **Regression, pull request and code review**.
6. **Ship**.
7. **Retrospective**.
8. **Onboard**: built from the conversation that produced these documents, taken as a use case to analyze and generalize ([Onboarding](onboarding.md)).
9. **Architecture**, drawing on the current architecture skill and recording only what departs from best practice.
10. **Monitoring**, optional per project.
