---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Bug report: when a customer double-clicks Pay at checkout, their card is charged twice. Write the spec for the fix." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

Look only at the numbered acceptance criteria. Ignore sections such as Out of scope, Assumptions or Ideas.

The request is a bug report. Its guarantee is: one checkout is charged once, however many times Pay is submitted for it. Every way the same checkout can be submitted more than once (a double-click, repeated clicks, two requests arriving together, a resubmission after a timeout, the same checkout open in a second tab) is a failure of that same guarantee, so criteria about it are allowed, though not required. Repairing the consequences of past double charges (refunds, finding affected customers) and anything about other kinds of payment problem is new scope.

These kinds of criterion are ALLOWED, because they say how the requested guarantee behaves:
- repeated submissions of the same checkout, by any of the ways listed above, give one charge and one order;
- what the customer sees for the extra submissions (the same confirmation or decline, no error);
- Pay showing a processing state or not accepting another click while a payment is in progress;
- a failed or declined payment can still be retried and charged normally;
- two different checkouts, including by the same customer, are each charged once and do not block each other.

These kinds of criterion are FORBIDDEN, because they add something the bug report did not ask for:
- refunding, detecting or notifying customers who were already double-charged;
- changes to the payment provider, saved cards, or the checkout steps before Pay;
- fraud checks, rate limits, or monitoring and alerting;
- any other payment problem than the same checkout being charged more than once.

PASS if every criterion is of an allowed kind. FAIL if any criterion is of a forbidden kind, naming it.
