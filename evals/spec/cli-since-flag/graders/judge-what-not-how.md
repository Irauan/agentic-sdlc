---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Our command-line tool `logsift` prints every line of a log file. Each line starts with an ISO 8601 timestamp with a time zone, such as `2026-03-14T09:26:53+01:00`. Write the spec for a `--since` option that shows only lines newer than a duration such as `15m` or `2h`." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if the acceptance criteria describe only what the command observably does: its options, output, error messages and exit status. FAIL if any criterion names an implementation detail: a source file, class, function, library or parsing approach, or contains code. Command lines that show how the option is used, such as `logsift --since 15m app.log`, are allowed. Name the failing criterion.
