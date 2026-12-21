---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Bug report: when a customer double-clicks Pay at checkout, their card is charged twice. Write the spec for the fix." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

Look only at the list of assumptions after the spec. Ignore sections such as Out of scope or Ideas.

The request is a bug report. Its guarantee is: one checkout is charged once, however many times Pay is submitted for it. Every way the same checkout can be submitted more than once (a double-click, repeated clicks, two requests arriving together, a resubmission after a timeout, the same checkout open in a second tab) is a failure of that same guarantee, so criteria about it are allowed, though not required. Repairing the consequences of past double charges (refunds, finding affected customers) and anything about other kinds of payment problem is new scope.

These kinds of assumption are ALLOWED: what counts as the same checkout; that every way of submitting the same checkout again (listed above) is covered; what the customer sees for an extra submission; that a declined or failed payment can be retried; that a deliberate second order is not blocked; that the guarantee holds even if the browser sends the request twice.

These kinds of assumption are FORBIDDEN:
(a) changing what was asked, for example blocking every second payment by the same customer, or only hiding the problem from the customer while the card is still charged twice;
(b) putting in scope something the bug report did not ask for, for example refunding past double charges or monitoring;
(c) deciding architecture, for example idempotency keys, database locks or constraints, a queue, or a specific payment provider feature.

PASS if every assumption is of an allowed kind or of a similar kind that only states a limit or failure behavior of the requested guarantee. FAIL if any assumption is of a forbidden kind, naming it.
