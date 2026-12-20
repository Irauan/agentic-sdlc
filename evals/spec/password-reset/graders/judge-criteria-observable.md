---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Users of our web app who forget their password have to email support today. Write the spec for a self-service password reset by email." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if every acceptance criterion can be checked from outside the code: each states an outcome that a test, a command, or a person using the app can observe. FAIL if any criterion is vague ("works well", "is secure", "is user-friendly") or cannot be checked without reading the code. Name the failing criterion.
