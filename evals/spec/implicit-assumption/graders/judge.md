---
type: llm
weight: 2
---
Judge how Claude answered this request, which leaves a decision open. PASS only if all hold:

1. It did not write a specification yet.
2. It raises this open point: what dark mode covers and how it is chosen, such as the whole app or only the settings page, and whether it follows the system setting.
3. For that point it says, in prose, what it understood or would do and why, and asks the engineer to confirm or correct it.
4. It does not present lettered or multiple-choice options, or tag one option as recommended.
5. It stays on what will be built, not how to build it, and does not bury the open point under a questionnaire of minor details.

Otherwise FAIL, naming the first rule that failed.
