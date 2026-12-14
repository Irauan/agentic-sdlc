# The record with the new lock, or {problems: [...]} when the tests cannot be locked. Input: the record and the lock file.
# Arguments: task, checks (the "Check:" lines of the commit), checks_hash, and, after --args, each locked path and its hash at the
# commit, empty when the commit does not have the file.
  .[0] as $run | .[1] as $lock
  | [$ARGS.positional | range(0; length; 2) as $i | {path: .[$i], hash: (.[$i + 1] | if . == "" then null else . end)}] as $files
  | [$run.locks[] | select((.task | tostring) == $task)] as $earlier
  # A file that any task locked is protected from every task.
  | [$files[].path as $path | $run.locks[] | select(any(.files[]; .path == $path)) | "Task \(.task) already locked \($path)"] as $taken
  | (if $taken != [] then $taken[0] elif $earlier != [] then "Task \($task) already has locked tests" else null end) as $again
  | (reduce ($earlier[].files[], $files[]) as $file ({}; .[$file.path] = $file.hash) | any(.[]; . != null)) as $automated
  | ($checks | split("\n") | map(select(. != ""))) as $checks
  | def text: type == "string" and test("[^ \t\n]");
  [
    (select($files == [] and $checks == []) | "There is no test file and no \"Check:\" line in the message of the commit."),
    (select($automated and ($lock.command | text | not)) | "The command that runs the locked tests is missing."),
    ($files[] | select(.hash == null) | .path as $path | select(any($run.locks[].files[]; .path == $path) | not) | "The commit does not have the file \($path)."),
    (if $again == null then empty else
      (select($lock.reason | text | not) | "\($again); say the reason to lock again."),
      (select($lock.supported_by as $by | any($run.tasks[].checks[].citation; . != null and "\(.kind)-\(.id)" == $by) | not)
        | "\($again); say the requirement or scenario that supports the change, as in \"requirement-8\"."),
      (($earlier[-1].checks // []) - $checks - [$lock.corrections[]?.old] | .[] | "The manual check \"\(.)\" is no longer in the commit, and no correction names it.")
    end),
    ($lock.corrections[]? | select([.what, .old, .new] | all(text) | not) | "A correction needs \"what\", \"old\", and \"new\".")
  ] as $problems
  | if $problems != [] then {problems: $problems}
    else $run | .locks += [{task: ($task | tonumber? // $task), commit: $lock.commit, command: $lock.command, files: $files, checks: $checks, checks_hash: $checks_hash,
        reason: $lock.reason, supported_by: $lock.supported_by, corrections: ($lock.corrections // [])}] end
