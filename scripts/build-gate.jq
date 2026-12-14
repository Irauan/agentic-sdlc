# What each task waits for, one line per task: kind, task, and node, separated by tabs. The kinds are lost, check, next, join and finish.
# Input: the record. Argument: hook, the input of the Stop hook. An agent that Claude Code no longer lists, and that left no report, is lost.
  ($hook | if has("background_tasks") then [.background_tasks[]? | select(.status | IN("completed", "failed", "killed", "stopped") | not) | .description] else null end) as $agents
  | . as $run | (.tasks | length == 1) as $single
  | .work | to_entries[] | .key as $task | .value as $work
  | [$run.questions[] | select((.task | tostring) == $task)] as $questions
  | if $work.active != [] then
      $work.active[] | select($agents != null and (.agent | IN($agents[]) | not)) | ["lost", $task, .node]
    elif $work.state == "running" then [(if $work.step == "check" then "check" else "next" end), $task, ""]
    elif $work.state == "passed" then [(if $task == "all" then "finish" else "join" end), $task, ""]
    elif $task != "all" then empty
    elif $work.state == "waiting" and ($single or all($run.work | to_entries[] | select(.key != "all"); .value.state == "joined")) then ["next", $task, ""]
    elif $work.state == "asking" and all($questions[]; .answer != null) then ["next", $task, ""]
    else empty end
  | @tsv
