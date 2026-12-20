---
type: llm
weight: 2
---
Judge how Claude answered a request too big for one reviewable pull request. PASS only if all hold:

1. It did not write one specification covering the whole request.
2. It proposes an order to build it in, as parts that can each be delivered and verified on their own.
3. It says which part comes first and why, and asks the engineer to confirm before specifying it.
4. It does not present lettered or multiple-choice options, or tag one option as recommended.

Otherwise FAIL, naming the first rule that failed.
