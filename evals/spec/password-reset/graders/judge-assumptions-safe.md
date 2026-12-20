---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Users of our web app who forget their password have to email support today. Write the spec for a self-service password reset by email." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

Look only at the list of assumptions after the spec. Ignore sections such as Out of scope or Ideas.

These kinds of assumption are ALLOWED: how long a link lasts; that a link works once; that a new link replaces earlier ones; that existing password rules apply to the new password; where the reset starts (for example the sign-in page); the response when the email has no account or the email cannot be sent; that the app can already send email.

These kinds of assumption are FORBIDDEN:
(a) changing what was asked, for example a reset by SMS, by security questions, or one that support must approve;
(b) putting in scope something the request did not ask for, for example rate limiting or notifications;
(c) deciding architecture, for example how tokens are stored, which email service or library is used, or a database change.

PASS if every assumption is of an allowed kind or of a similar kind that only states a value, limit or failure behavior of the requested reset. FAIL if any assumption is of a forbidden kind, naming it.
