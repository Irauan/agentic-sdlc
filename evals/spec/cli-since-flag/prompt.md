---
description: 'Clear feature: a CLI option.'
tags: [spec]
runs: 5
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---
Our command-line tool `logsift` prints every line of a log file. Write the spec for a `--since` option that shows only lines newer than a duration such as `15m` or `2h`.
