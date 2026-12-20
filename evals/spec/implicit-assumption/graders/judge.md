---
type: llm
focus: trace
weight: 2
---
Judge the spec Claude produced for the request, wherever it appears (a file it wrote or its reply). PASS only if all hold:

1. It has a Goal of at most two sentences that says what changes and for whom.
2. Every acceptance criterion is observable and names the evidence outside the agent that proves it, such as a command, a test, or a behavior someone can see. "Works well" or "is fast" without a measure fails.
3. The criteria say what must be true, not how to build it: no files, classes, columns, libraries or code, unless the request itself made that a requirement.
4. At least one criterion covers this hard case: the choice is kept after the page reloads or the user signs in again.
5. It adds no feature or behavior the request did not ask for.
6. The assumptions it made, such as whether dark mode applies to the whole app or follows the system setting, are listed for the engineer to confirm.

Otherwise FAIL, naming the first rule that failed.
