---
description: 'Nothing open: a non-functional requirement with a number.'
tags: [spec]
runs: 5
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---
Product search got slow as the catalog grew. Write the spec: search must answer within 300 ms at the 95th percentile with one million products.
