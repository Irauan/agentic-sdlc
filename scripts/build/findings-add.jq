# The number of a fail, and the record with it: {record, print}, or {problem}. Input: the record, the finding file, the fail that
# findings-fail.jq found, and the commits of the record that already had the problem.
    .[0] as $run | .[1] as $file | .[2] as $fail | .[3] as $having
    | def has_it: . as $commit | $having | index([$commit]) != null;
    ($run.runs[] | select(.number == $file.run)) as $found
    | ($file.number // $fail.known) as $known
    | def link($number): (.runs[] | select(.number == $file.run)) |= (
        (.checklist[] | select(.result == "fail" and .item == $file.item) | .finding) = $number
        | .failures |= (to_entries | map(if "failure-\(.key + 1)" == $file.item then .value.finding = $number else . end | .value)));
    if $fail.finding != null then {problem: "This fail is already finding \($fail.finding)."}
    elif $fail.before == true then {problem: "This test already failed before the story, so it is not a finding."}
    elif $known != null then
      if any($run.findings[]; .number == $known) | not then {problem: "There is no finding \($known)."}
      else {print: $known, record: ($run | link($known)
        | (.findings[] | select(.number == $known)) |= (
            .sent_to = $fail.send_to
            | if .status != "" then .again += [$file.run] | .status = "" | .status_run = null | .status_evidence = null else . end))} end
    else
      (([$run.findings[].number] | max // 0) + 1) as $number
      | (if $fail.since == null then "unknown"
         elif $run.base | has_it then "before"
         else [$run.runs[] | select((.commit | has_it) and (.from | has_it | not))] | sort_by(.number) | first // "unknown" end) as $by
      | (if $by == "unknown" then "unknown"
         elif $by != "before" and $by.received != [] then "fix"
         elif any($run.runs[]; .number < $found.number and .node == $found.node and (.commit | has_it)
           and (.task == $found.task or $found.task == "all" or ($by != "before" and .task == $by.task))) then "missed"
         else "new" end) as $origin
      | {print: $number, record: ($run | link($number) | .findings += [{number: $number} + ($fail | {problem, evidence, breaks, place, harm})
        + {found: {task: $found.task, round: $found.round, run: $found.number}, since: $fail.since,
           introduced: (if $by | type == "object" then {task: $by.task, round: $by.round, run: $by.number} else $by end),
           origin: $origin, sent_to: $fail.send_to, attempts: 0, again: [], closings: [], status: "", status_run: null, status_evidence: null}])}
    end
