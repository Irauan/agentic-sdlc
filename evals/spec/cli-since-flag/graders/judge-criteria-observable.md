---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Our command-line tool `logsift` prints every line of a log file. Each line starts with an ISO 8601 timestamp with a time zone, such as `2026-03-14T09:26:53+01:00`. Write the spec for a `--since` option that shows only lines newer than a duration such as `15m` or `2h`." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if every acceptance criterion can be checked from outside the code: each states an outcome a test or a command run can observe, such as the lines printed or the exit status. FAIL if any criterion is vague ("works well", "is fast", "is intuitive") or cannot be checked without reading the code. Name the failing criterion.
