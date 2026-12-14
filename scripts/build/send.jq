# The documents of the run that the issue does not have as they are, one per line: the name, a tab, and the number of the one to
# update, nothing to create it, or "many". Input, with -n: the documents of the issue, where no answer at all means none.
# Arguments: tasks and build, the texts of tasks.md and build.md.
def plain: gsub("\r"; "") | sub("\n+$"; "");
first(inputs, []) as $documents
| {"tasks.md": $tasks, "build.md": $build} | to_entries[] | .key as $name | (.value | plain) as $text
| [$documents[] | select(.name == $name)]
| select(length == 1 and (.[0].body | plain) == $text | not)
| "\($name)\t\(if length > 1 then "many" else .[0].number // "" end)"
