---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Write the spec for a button on the orders page that exports to a CSV file every order matching the table's current filters, across all pages, with the columns the table shows." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if every acceptance criterion can be checked from outside the code: each states an outcome that a test, a command, or a person using the app can observe, such as opening the downloaded file. FAIL if any criterion is vague ("works well", "is fast", "is user-friendly") or cannot be checked without reading the code. Name the failing criterion.
