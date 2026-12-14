# The report of run-tests.sh, from its checklist: the first new failure fails every item, without one they pass.
(if $failures != [] then {result: "fail"} + ($failures[0] | del(.test, .before))
 elif $ran == "" then {result: "not applicable", evidence: "There is no automated test to run."}
 else {result: "pass", evidence: "\($ran) passed on a clean copy of \($head[:7])."} end) as $answer
| {task: ($task | tonumber? // $task), round: $round, node: "run-tests", result: (if $failures == [] then "pass" else "fail" end), commit: $head, started_at: $started, tokens: null,
   checklist: map({item} + $answer + (if .item == "done-4" and ($architecture | not) then {evidence: "\($answer.evidence) The architecture was not checked, since the repository has no architecture tests."} else {} end)),
   closed: [], departures: [], extra_files: [], missing: [], question: null, lock: null}
