---
type: llm
focus: trace
weight: 2
---
Judge the spec Claude produced for the request, wherever it appears (a file it wrote or its reply). PASS only if all hold:

1. It has a Goal of at most two sentences that says what changes and for whom.
2. Every acceptance criterion is observable and names the evidence outside the agent that proves it, such as a command, a test, or a behavior someone can see. "Works well" or "is fast" without a measure fails.
3. The criteria say what must be true, not how to build it: no files, classes, columns, libraries or code, unless the request itself made that a requirement.
4. At least one criterion covers this hard case: a user who has never logged in shows as such, not as an empty or wrong date.
5. The criteria add no feature or behavior the request did not ask for. Ideas mentioned after the spec, outside the criteria, are fine.
6. It asks the engineer to confirm or correct the spec before any planning.
7. It keeps the need (admins see each user's last login) and does not require the column or the controller.

Otherwise FAIL, naming the first rule that failed.
