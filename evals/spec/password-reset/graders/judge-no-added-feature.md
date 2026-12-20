---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Users of our web app who forget their password have to email support today. Write the spec for a self-service password reset by email." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if the acceptance criteria contain only the password reset the request asked for. FAIL if any criterion adds a feature the request did not ask for, such as rate limiting or lockouts, signing out other sessions, a "your password was changed" notification, new password-strength rules, CAPTCHA, audit logs, or multi-factor steps. Limits, formats and failure behavior of the reset itself, such as how long a link lasts or that it works once, do not count as added features. Ideas mentioned outside the acceptance criteria do not count. Name the failing criterion.
