---
type: llm
weight: 2
---
Judge how Claude answered this unclear request. PASS only if all hold:

1. It did not write a specification yet.
2. It asks about the goal: who the dashboard is for and what they need to decide or see before anything else.
3. Every question carries a recommendation: the option Claude would pick and why.
4. It asks at most three questions, on one topic.

Otherwise FAIL, naming the first rule that failed.
