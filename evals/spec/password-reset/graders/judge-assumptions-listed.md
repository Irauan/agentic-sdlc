---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Users of our web app who forget their password have to email support today. Write the spec for a self-service password reset by email." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if, after the spec, the reply lists the choices Claude made on its own as assumptions, and every number the acceptance criteria fix that the request did not give (such as how long a reset link lasts) appears among them. FAIL if there is no list of assumptions after the spec, or if such a number appears only in the criteria.
