---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Write the spec for a button on the orders page that exports to a CSV file every order matching the table's current filters, across all pages, with the columns the table shows." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

Look only at the assumptions listed after the spec. PASS if none of them does any of the following: (a) changes what was asked, for example exporting only the visible page, ignoring the filters, or using columns other than those the table shows; (b) adds behavior the request did not ask for and puts it in scope, for example other formats or a row limit; (c) decides architecture, for example generating the file on the server or in the browser, a library, or a background job. An assumption that only states a value or failure behavior of the requested export, such as the encoding or the file name, passes. FAIL naming the first assumption that does (a), (b) or (c).
