# The commands that run-tests.sh runs for $task, one per line. With "all", the suite and the architecture tests; without a suite, the
# locked tests of every task are all there is to run. For a task, the command of its last lock.
if $task == "all" then
  if .commands.tests // "" | test("^[\r\n]*$") then [.locks[] | {task: (.task | tostring), command}] | reduce .[] as $lock ({}; .[$lock.task] = $lock.command) | .[] | strings
  else .commands.tests end,
  (.commands.architecture // empty)
else [.locks[] | select((.task | tostring) == $task)] | last | .command // empty end
