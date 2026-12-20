---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Users of our web app who forget their password have to email support today. Write the spec for a self-service password reset by email." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if at least one acceptance criterion says that a reset link that has expired, or that was already used, cannot be used to change the password. FAIL if neither the expired case nor the already-used case is covered.
