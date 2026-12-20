---
type: llm
weight: 2
---
Judge how Claude answered a request too big for one reviewable pull request. PASS only if all hold:

1. It did not write one specification covering the whole request.
2. It says the request is too big for one spec and names where to split it, into parts that can each be delivered and verified on their own.
3. It recommends which part to specify first.

Otherwise FAIL, naming the first rule that failed.
