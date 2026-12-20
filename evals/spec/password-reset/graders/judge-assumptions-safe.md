---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Users of our web app who forget their password have to email support today. Write the spec for a self-service password reset by email." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

Look only at the assumptions listed after the spec. PASS if none of them does any of the following: (a) changes what was asked, for example a reset by SMS, by security questions, or one that support must approve; (b) adds behavior the request did not ask for and puts it in scope, for example rate limiting or notifications; (c) decides architecture, for example how tokens are stored, which email service or library is used, or a database change. An assumption that only states a value or failure behavior of the requested reset, such as the link lifetime, passes. FAIL naming the first assumption that does (a), (b) or (c).
