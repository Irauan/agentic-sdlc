# The reasons why work does not pass, one per line. Input: the record and the items each node must answer, {node: [item]}.
# Arguments: task, head (the branch's last commit), and lock (what check-lock.sh said, empty when the lock holds).
  .[0] as $run | .[1] as $expected
  | def of_task: (.task | tostring) == $task;
  ($lock | gsub("\r"; "") | split("\n")[] | select(. != "")),
  (select([$run.locks[] | select($task == "all" or of_task)] == []) | "No test or manual check is locked."),
  ($run.findings[] | select(.status == "" and ($task == "all" or (.found.task | tostring) == $task)) | "Finding \(.number) is open: \(.problem)"),
  ($run.questions[] | select(of_task and .answer == null) | "Question \(.number) has no answer: \(.reason)"),
  ($run.work[$task].active[] | "The node \(.node) is still running."),
  (if $task == "all" then $run.work | to_entries[] | select(.key != "all" and .value.state != "joined") | "Task \(.key) has not joined the feature branch." else empty end),
  ("run-tests", "verify", "review" | . as $node
    # A task without scenarios and manual checks needs no verification.
    | select($node != "verify" or $expected.verify != [])
    | ([$run.runs[] | select(of_task and .node == $node)] | last) as $last
    | if $last == null then "The node \($node) did not run."
      elif $last.commit != $head then "The node \($node) ran on commit \($last.commit[:7]), and the branch is at \($head[:7])."
      else
        (select($last.result != "pass") | "The result of \($node) is \($last.result)."),
        ($expected[$node] - [$last.checklist[].item] | .[] | "The item \(.) of \($node) was not answered."),
        ($last.checklist[] | select(.result == "fail") | "The item \(.item) of \($node) failed."),
        ($last.checklist[] | select(.result | IN("pass", "fail", "not applicable") | not) | "The item \(.item) of \($node) has no result."),
        ($last.checklist[] | select(.evidence | type != "string" or (test("[^ \t\n]") | not)) | "The item \(.item) of \($node) has no evidence.")
      end)
  | "- \(.)"
