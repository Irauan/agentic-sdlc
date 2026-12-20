---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Write the spec for a button on the orders page that exports to a CSV file every order matching the table's current filters, across all pages, with the columns the table shows." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if the Goal has at most two sentences and says what changes (users can export the filtered orders to a CSV file) and for whom (people who use the orders page). FAIL if it has three or more sentences, or if it does not say who benefits.
