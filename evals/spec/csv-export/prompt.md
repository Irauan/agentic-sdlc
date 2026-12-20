---
description: 'Nothing open: export the filtered orders to CSV.'
tags: [spec]
runs: 5
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
---
Write the spec for a button on the orders page that exports to a CSV file every order matching the table's current filters, across all pages, with the columns the table shows.
