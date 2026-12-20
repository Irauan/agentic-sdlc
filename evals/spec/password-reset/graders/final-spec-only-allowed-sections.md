---
type: regex
target: trace
pattern: '"name":"Write","input":\{"file_path":"[^"]*[\\/]\.ai[\\/]+work[\\/]+0001-[^"\\/]+[\\/]+spec\.md","content":"(?:[^"\\]|\\.)*?\\n#{1,2} (?!(?:Goal|Acceptance criteria|Out of scope)\\n)(?:[^"\\]|\\.)*"\}(?![\s\S]*"name":"(?:Write|Edit)","input":\{"file_path":"[^"]*[\\/]spec\.md")'
match: not_contains
---
