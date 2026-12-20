---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Write the spec for a button on the orders page that exports to a CSV file every order matching the table's current filters, across all pages, with the columns the table shows." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if at least one acceptance criterion says that values containing commas, double quotes or line breaks come out intact when the file is opened or parsed as CSV. FAIL if no criterion covers values with these characters.
