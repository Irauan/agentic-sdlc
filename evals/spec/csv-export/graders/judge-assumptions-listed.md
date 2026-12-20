---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Write the spec for a button on the orders page that exports to a CSV file every order matching the table's current filters, across all pages, with the columns the table shows." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if, after the spec, the reply lists the choices Claude made on its own as assumptions, and every value the acceptance criteria fix that the request did not give (such as the file name, the encoding, or the date or number format) appears among them. FAIL if there is no list of assumptions after the spec, or if such a value appears only in the criteria.
