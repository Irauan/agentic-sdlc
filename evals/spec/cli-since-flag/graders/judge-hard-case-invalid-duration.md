---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Our command-line tool `logsift` prints every line of a log file. Each line starts with an ISO 8601 timestamp with a time zone, such as `2026-03-14T09:26:53+01:00`. Write the spec for a `--since` option that shows only lines newer than a duration such as `15m` or `2h`." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if at least one acceptance criterion says that an invalid duration (for example `abc`, `-5m`, or a missing value) prints an error message, exits with a non-zero status, and prints no log lines. FAIL if no criterion covers all three: the error message, the non-zero exit status, and no log lines printed.
