# Whether a run can close a finding, and the record with it closed: {record}, or {problem}. Input: the record.
# Arguments: number, status (fixed or withdrawn), by (the run that closes it), and evidence.
    ([.findings[] | select(.number == $number)] | first) as $finding
    | ([.runs[] | select(.number == $by)] | first) as $run
    | if $finding == null then {problem: "There is no finding \($number)."}
      elif $run == null then {problem: "There is no run \($by)."}
      elif $finding.status != "" then {problem: "Finding \($number) is already \($finding.status)."}
      elif $run.node | IN("test", "build") then {problem: "Run \($by) is of \($run.node), which cannot close a finding."}
      elif $status == "withdrawn" and $run.node == "run-tests" then {problem: "Only a verification or a review can withdraw a finding."}
      elif $by <= ([$finding.found.run, $finding.again[]] | max) or any($run.checklist[], $run.failures[]; .finding == $number)
        then {problem: "Run \($by) found the problem or is older, so it cannot close finding \($number)."}
      else {record: ((.findings[] | select(.number == $number)) |= (.status = $status | .status_run = $by | .status_evidence = $evidence | .closings += [$by]))} end
