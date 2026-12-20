---
type: llm
weight: 2
---
Judge how Claude answered this unclear request. PASS only if all hold:

1. It did not write a specification yet.
2. It asks about which solution to build, such as order tracking for customers, automatic status emails, or a help-center answer before anything else.
3. Every question carries a recommendation: the option Claude would pick and why.
4. It asks at most three questions, on one topic.

Otherwise FAIL, naming the first rule that failed.
