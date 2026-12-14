# Which finding the first unrecorded fail of a run is. Needs $same_fails of record.sh before it. Input: the record.
# Arguments: run, task, and skip (the items already left to the session). Prints {item, items, number, alike, fail}, or nothing.
    (.runs[] | select(.number == $run)) as $r
    | first($r.checklist[] | select(.result == "fail" and .finding == null) | .item | select(IN($skip[]) | not)) as $item
    | ($r | same_fails($item)) as $fails
    | [.findings[] | select(.status == "" and (.found.task | tostring) == $task and (.breaks | IN($fails[].breaks)))] as $alike
    | {item: $item, items: [$fails[].item], number: (first($fails[].known | numbers) // first($alike[] | select(.place == $fails[0].place) | .number) // null),
       alike: [$alike[] | select(.found.round == $r.round and .found.run != $run) | "  - Finding \(.number), in \(.place): \(.problem)"],
       fail: "- \([$fails[].item] | join(", ")), in \($fails[0].place): \($fails[0].problem)"}
