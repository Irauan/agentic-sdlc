#!/usr/bin/env bash
# Self-check for build/slots.sh: run with `bash scripts/test-build-slots.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo; start_sample >/dev/null
clean=$(read_record 7)
# Each task is [number, needs, files, state]. The rest of the record stays as it was.
starts() { # starts <name> <expected numbers> <slots> <tasks as JSON> [jq change]
  save_record 7 "$clean"
  change_record --argjson slots "$3" --argjson tasks "$4" '.slots = $slots | .work.all as $all
    | .tasks = [$tasks[] | {number: .[0], needs: .[1], files: [.[2][] | {path: .}]}]
    | .work = ([$tasks[] | {key: (.[0] | tostring), value: ($all + {state: .[3]})}] | from_entries + {all: $all}) | '"${5:-.}"
  local out; out=$(bash "$scripts/build/slots.sh" 7 2>&1 | paste -sd ' '); [[ $out == "$2" ]] && ok "$1" || bad "$1 (expected: $2)" "$out"
}
w='"waiting"' r='"running"' j='"joined"' a='"asking"'
five="[[1,[],[\"a\"],$w],[2,[],[\"b\"],$w],[3,[],[\"c\"],$w],[4,[],[\"d\"],$w],[5,[],[\"e\"],$w]]"
starts "three slots" "1 2 3" 3 "$five"
starts "one slot" "1" 1 "$five"
starts "one slot in use" "" 1 "${five/$w/$r}"
starts "two in use, one free" "3" 3 "[[1,[],[\"a\"],$r],[2,[],[\"b\"],\"passed\"],[3,[],[\"c\"],$w],[4,[],[\"d\"],$w]]"
starts "a task whose needs have not joined" "3" 3 "[[1,[],[\"a\"],$r],[2,[1],[\"b\"],$w],[3,[],[\"c\"],$w]]"
starts "one that passed and did not join is not enough" "" 3 "[[1,[],[\"a\"],\"passed\"],[2,[1],[\"b\"],$w]]"
starts "a task whose needs have joined" "2" 3 "[[1,[],[\"a\"],$j],[2,[1],[\"a\"],$w]]"
starts "a file in common with one that runs, and a later one takes the slot" "3" 3 "[[1,[],[\"a\",\"b\"],$r],[2,[],[\"b\"],$w],[3,[],[\"c\"],$w]]"
starts "a file in common between two that are ready" "1 3" 3 "[[1,[],[\"a\"],$w],[2,[],[\"a\"],$w],[3,[],[\"c\"],$w]]"
starts "a file that the build added" "" 3 "[[1,[],[\"a\"],$r],[2,[],[\"b\"],$w]]" '.runs = [{task: 1, extra_files: ["b"]}]'
ask='.questions = [{task: 1, answer: null}]'
starts "a task stopped for the user frees its slot and keeps its files" "3" 1 "[[1,[],[\"a\"],$a],[2,[],[\"a\"],$w],[3,[],[\"c\"],$w]]" "$ask"
starts "a task that needs the stopped one waits" "" 3 "[[1,[],[\"a\"],$a],[2,[1],[\"b\"],$w]]" "$ask"
starts "an answered one comes first" "1" 1 "[[1,[],[\"a\"],$a],[3,[],[\"c\"],$w]]" '.questions = [{task: 1, answer: "Yes."}]'
starts "a run that ended" "" 3 "$five" '.ended = {}'
starts "a single task" "" 3 "[[1,[],[\"a\"],$w]]"
finish
