---
type: regex
target: trace
pattern: '(?:"name":"Write","input":\{"file_path":"[^"]*[\\/]\.ai[\\/]+work[\\/]+0001-[^"\\/]+[\\/]+spec\.md","content":"(?:[^"\\]|\\.)*?```(?:[^"\\]|\\.)*"\}(?![\s\S]*(?:"name":"Write","input":\{"file_path":"[^"]*[\\/]\.ai[\\/]+work[\\/]+0001-[^"\\/]+[\\/]+spec\.md"|"name":"Edit","input":\{(?:"replace_all":(?:true|false),)?"file_path":"[^"]*[\\/]\.ai[\\/]+work[\\/]+0001-[^"\\/]+[\\/]+spec\.md","old_string":"(?:[^"\\]|\\.)*?```))|"name":"Edit","input":\{(?:"replace_all":(?:true|false),)?"file_path":"[^"]*[\\/]\.ai[\\/]+work[\\/]+0001-[^"\\/]+[\\/]+spec\.md","old_string":"(?:[^"\\]|\\.)*","new_string":"(?:[^"\\]|\\.)*?```(?:[^"\\]|\\.)*"\}(?![\s\S]*"name":"Write","input":\{"file_path":"[^"]*[\\/]\.ai[\\/]+work[\\/]+0001-[^"\\/]+[\\/]+spec\.md"))'
match: not_contains
---
