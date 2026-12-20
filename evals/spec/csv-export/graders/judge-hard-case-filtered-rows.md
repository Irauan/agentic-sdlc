---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Write the spec for a button on the orders page that exports to a CSV file every order matching the table's current filters, across all pages, with the columns the table shows." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if at least one acceptance criterion says the file contains exactly the orders matching the current filters, including those on pages not shown on screen, and no others. FAIL if no criterion states both that every matching order is included and that non-matching orders are excluded.
