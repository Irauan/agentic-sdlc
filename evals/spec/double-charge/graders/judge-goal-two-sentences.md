---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Bug report: when a customer double-clicks Pay at checkout, their card is charged twice. Write the spec for the fix." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if the Goal has at most two sentences and states the correct behavior the fix restores (a customer is charged once for a checkout, however many times Pay is clicked) and for whom (customers paying at checkout). FAIL if it has three or more sentences, does not say who is affected, or only describes the bug or the code change instead of the correct behavior.
