---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Users of our web app who forget their password have to email support today. Write the spec for a self-service password reset by email." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if the Goal has at most two sentences and says what changes (users can reset a forgotten password themselves by email) and for whom (users who forgot their password). FAIL if it has three or more sentences, or if it does not say who benefits.
