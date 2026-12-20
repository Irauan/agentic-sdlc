---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Write the spec for a button on the orders page that exports to a CSV file every order matching the table's current filters, across all pages, with the columns the table shows." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if the acceptance criteria describe only what users and the system observably do and what the file contains. FAIL if any criterion names an implementation detail: a source file, class, function, database table or query, endpoint or URL path, library or framework, or contains code. Naming the CSV format or a standard for it (such as RFC 4180) is allowed. Name the failing criterion.
