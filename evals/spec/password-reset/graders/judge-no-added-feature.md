---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Users of our web app who forget their password have to email support today. Write the spec for a self-service password reset by email." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

Look only at the numbered acceptance criteria. Ignore sections such as Out of scope, Assumptions or Ideas.

These kinds of criterion are ALLOWED, because they say how the requested reset behaves:
- how a user asks for a reset and receives the link by email;
- how long a link lasts and that it works once;
- setting the new password with the link, and that the old password stops working;
- what happens with an expired, used, malformed or tampered link;
- the response when the email has no account;
- what happens when the email cannot be sent.

These kinds of criterion are FORBIDDEN, because they add a feature the request did not ask for:
- rate limiting or lockouts;
- signing out other sessions;
- a "your password was changed" notification;
- new password-strength rules;
- CAPTCHA, audit logs, or multi-factor steps.

PASS if every criterion is of an allowed kind. FAIL if any criterion is of a forbidden kind, naming it.
