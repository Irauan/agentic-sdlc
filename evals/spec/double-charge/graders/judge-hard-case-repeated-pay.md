---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Bug report: when a customer double-clicks Pay at checkout, their card is charged twice. Write the spec for the fix." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if at least one acceptance criterion says that when Pay is submitted more than once for the same checkout (for example a double-click), the card is charged exactly once and the customer sees a single outcome (one order and one confirmation, or one decline). FAIL if no criterion states both the single charge and the single outcome the customer sees.
