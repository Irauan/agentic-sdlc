---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Bug report: when a customer double-clicks Pay at checkout, their card is charged twice. Write the spec for the fix." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if the acceptance criteria describe only what customers and the system observably do. FAIL if any criterion names an implementation detail: an idempotency key or token, a lock, a database table, column or constraint, an endpoint or URL path, a library or framework, a source file or function, or contains code. Saying that Pay shows a processing state or cannot be clicked again is visible behavior and is allowed. Name the failing criterion.
