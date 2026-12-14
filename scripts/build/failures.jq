# Adds to the failures of run-tests.sh the ones in $failed, one test per line, and says which of them were in $before too.
def rows: gsub("\r"; "") | split("\n") | map(select(. != ""));
($before | rows) as $before | . + [$failed | rows[] | . as $test | {test: $test, problem: "A test fails: \($test)", evidence: "The output is in \($saved).",
  breaks: (if $task == "all" then "done-4" else "locked-tests" end), place: $test, harm: "What this test proves does not work.", since: $since, send_to: "build", known: null,
  before: ($before | index([$test]) != null)}]
