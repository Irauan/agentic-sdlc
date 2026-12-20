---
description: 'Nothing open: a CLI option.'
tags: [spec]
runs: 5
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
---
Our command-line tool `logsift` prints every line of a log file. Each line starts with an ISO 8601 timestamp with a time zone, such as `2026-03-14T09:26:53+01:00`. Write the spec for a `--since` option that shows only lines newer than a duration such as `15m` or `2h`.
