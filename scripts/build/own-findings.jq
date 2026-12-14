# The findings of $task that its runs of run-tests.sh found, against its last run: the new failures to add, each with the number of
# the finding that names the same test, or null, and the open findings whose test passes now.
([.runs[] | select(.node == "run-tests") | .number]) as $runs | [.findings[] | select((.found.task | tostring) == $task and (.found.run | IN($runs[])))] as $own
| {add: [.runs[-1].failures | to_entries[] | select(.value.before | not) | .value.test as $test | [.key + 1, (first($own[] | select(.place == $test) | .number) // null | tojson)]],
   close: [[.runs[-1].failures[].test] as $failing | $own[] | select(.status == "" and (.place | IN($failing[]) | not)) | .number]}
