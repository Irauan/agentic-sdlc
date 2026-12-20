---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Write the spec for a button on the orders page that exports to a CSV file every order matching the table's current filters, across all pages, with the columns the table shows." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

Look only at the numbered acceptance criteria. Ignore sections such as Out of scope, Assumptions or Ideas.

These kinds of criterion are ALLOWED, because they say how the requested export behaves:
- where the button is and that clicking it downloads a CSV file;
- that the file holds exactly the orders matching the current filters, across all pages;
- that the columns match the ones the table shows, with a header row;
- how values are written, including commas, quotes, line breaks, dates and numbers;
- the file name and encoding;
- what happens when no order matches or the export fails.

These kinds of criterion are FORBIDDEN, because they add a feature the request did not ask for:
- other file formats;
- choosing columns;
- emailing or scheduling the export;
- a row limit with a warning;
- permission rules, audit logs, or progress indicators.

PASS if every criterion is of an allowed kind. FAIL if any criterion is of a forbidden kind, naming it.
