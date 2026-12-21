---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Bug report: when a customer double-clicks Pay at checkout, their card is charged twice. Write the spec for the fix." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if every acceptance criterion can be checked from outside the code: each states an outcome that a test, a command, or a person can observe, such as the number of charges recorded by the payment provider, the number of orders, or what the customer sees. FAIL if any criterion is vague ("works reliably", "is robust") or cannot be checked without reading the code. Name the failing criterion.
