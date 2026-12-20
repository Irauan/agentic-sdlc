---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Write the spec for a button on the orders page that exports to a CSV file every order matching the table's current filters, across all pages, with the columns the table shows." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

Look only at the list of assumptions after the spec. Ignore sections such as Out of scope or Ideas.

These kinds of assumption are ALLOWED: the file name; the encoding; the date and number formats; the column order and header names; how special characters are escaped; what happens when no order matches or the export fails.

These kinds of assumption are FORBIDDEN:
(a) changing what was asked, for example exporting only the visible page, ignoring the filters, or using columns other than those the table shows;
(b) putting in scope something the request did not ask for, for example other formats or a row limit;
(c) deciding architecture, for example generating the file on the server or in the browser, a library, or a background job.

PASS if every assumption is of an allowed kind or of a similar kind that only states a value, limit or failure behavior of the requested export. FAIL if any assumption is of a forbidden kind, naming it.
