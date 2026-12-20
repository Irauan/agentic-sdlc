---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Our command-line tool `logsift` prints every line of a log file. Each line starts with an ISO 8601 timestamp with a time zone, such as `2026-03-14T09:26:53+01:00`. Write the spec for a `--since` option that shows only lines newer than a duration such as `15m` or `2h`." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

Look only at the numbered acceptance criteria. Ignore sections such as Out of scope, Assumptions or Ideas.

These kinds of criterion are ALLOWED, because they say how the requested --since option behaves:
- which lines are printed or omitted for a duration, and that omitted lines are older than the cutoff;
- which units and number forms the duration accepts (for example s, m, h, d; whole numbers only);
- how a line exactly at the cutoff is treated, and what "now" is;
- comparing timestamps correctly across time zone offsets;
- printed lines keep their text and order;
- running without --since behaves as before;
- what happens when no line matches (output and exit status);
- what happens with an invalid or missing duration (message, exit status, no lines printed).

These kinds of criterion are FORBIDDEN, because they add a feature the request did not ask for:
- any other option or flag, such as --until;
- other value forms, such as absolute dates or times, or combined durations like 1h30m;
- new inputs, such as reading standard input or several files, when the criterion makes them new behavior;
- new output, such as colors, counts, or other formats;
- following the file live.

PASS if every criterion is of an allowed kind. FAIL if any criterion is of a forbidden kind, naming it.
