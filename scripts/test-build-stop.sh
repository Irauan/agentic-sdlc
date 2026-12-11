#!/usr/bin/env bash
# Self-check for build/stop.sh: run with `bash scripts/test-build-stop.sh`.
source "$(dirname "$0")/test-build-start.sh"
sample_repo; start_sample >/dev/null
clean=$(read_record 7)
# Each case is a list of rounds of task 1, as build and review, with what each review found and closed. Run numbers are round * 2 - 1
# for the build and round * 2 for the review. A finding is [number, round found, origin, rounds that closed it, rounds that found it again].
rounds() { # rounds <last round> <findings as JSON> [first round that counts]
  save_record 7 "$clean"
  change_record --argjson last "$1" --argjson findings "$2" --argjson first "${3:-1}" '
    def open_at($r): [$findings[] | select(.[1] < $r and (([.[3][] | select(. < $r)] | max // 0) <= ([.[1], .[4][] | select(. < $r)] | max))) | .[0]];
    .work["1"] += {state: "running", round: $last, counted_from: $first}
    | .runs = [range(1; $last + 1) | . as $r
        | {number: ($r * 2 - 1), task: 1, round: $r, node: "build", received: open_at($r)}, {number: ($r * 2), task: 1, round: $r, node: "review", received: open_at($r)}]
    | .findings = [$findings[] | {number: .[0], problem: "Problem \(.[0])", place: "greet.sh", found: {task: 1, round: .[1], run: (.[1] * 2)}, origin: .[2], sent_to: "build",
        closings: (.[3] | map(. * 2)), again: (.[4] | map(. * 2)), status: (if (.[3] | max // 0) > ([.[1], .[4][]] | max) then "fixed" else "" end)}]'
}
goes_on() { # goes_on <name> <rounds arguments...>
  rounds "${@:2}"; local out; out=$(bash "$scripts/build/stop.sh" 7 1 2>&1) && [[ -z $out ]] && ok "$1" || bad "$1" "$out"
}
stops() { # stops <name> <condition> <rounds arguments...>
  rounds "${@:3}"; local out
  if out=$(bash "$scripts/build/stop.sh" 7 1 2>&1) || [[ $(sed '/^$/,$d' <<<"$out") != "$2" || $out != *"Open findings:"* ]]; then bad "$1 (expected only: $2)" "$out"; else ok "$1"; fi
}
goes_on "nothing found" 1 '[]'

fixes="Fixes introduced new problems in three rounds in a row."
goes_on "fixes introduced problems in two rounds" 3 '[[1,1,"new",[2],[]],[2,2,"fix",[3],[]],[3,3,"fix",[],[]]]'
stops "fixes introduced problems in three rounds" "$fixes" 4 '[[1,1,"new",[2],[]],[2,2,"fix",[3],[]],[3,3,"fix",[4],[]],[4,4,"fix",[],[]],[5,1,"new",[3],[]],[6,1,"new",[4],[]]]'
goes_on "the same, after the user let it go on" 4 '[[1,1,"new",[2],[]],[2,2,"fix",[3],[]],[3,3,"fix",[4],[]],[4,4,"fix",[],[]],[5,1,"new",[3],[]],[6,1,"new",[4],[]]]' 3

still="Finding 1 is still there after 2 attempts to fix it."
goes_on "still there after one attempt" 2 '[[1,1,"new",[],[]]]'
stops "still there after two attempts" "$still" 3 '[[1,1,"new",[],[]]]'
stops "came back after two attempts" "$still" 4 '[[1,1,"new",[2],[3]],[2,1,"new",[4],[]],[3,1,"new",[2],[]]]'
goes_on "the attempts before the user let it go on do not count" 4 '[[1,1,"new",[],[]]]' 4
stops "two more attempts after it" "$still" 5 '[[1,1,"new",[],[]]]' 4
rounds 3 '[[1,1,"new",[],[]]]'; change_record 'del(.runs[-1])'
check "an attempt that nobody checked yet" bash "$scripts/build/stop.sh" 7 1

shrink="The number of open findings did not shrink for three rounds in a row."
goes_on "did not shrink for two rounds" 3 '[[1,1,"new",[2],[]],[2,2,"new",[3],[]],[3,3,"new",[],[]]]'
stops "did not shrink for three rounds" "$shrink" 4 '[[1,1,"new",[2],[]],[2,2,"new",[3],[]],[3,3,"new",[4],[]],[4,4,"new",[],[]]]'
goes_on "the same, after the user let it go on" 4 '[[1,1,"new",[2],[]],[2,2,"new",[3],[]],[3,3,"new",[4],[]],[4,4,"new",[],[]]]' 2
goes_on "three rounds that find only older problems, and shrink in one" 4 \
  '[[1,1,"new",[2],[]],[2,1,"new",[3],[]],[3,2,"missed",[3],[]],[4,3,"missed",[4],[]],[5,4,"missed",[],[]]]'
check "each keeps its origin" record_has '[.findings[].origin] == ["new", "new", "missed", "missed", "missed"]'

# Open findings shrink and grow in turns, so that only the number of rounds stops it.
turns='[[1,1,"new",[2],[]],[2,1,"new",[2],[]],[3,2,"new",[3],[]],[4,3,"new",[4],[]],[5,3,"new",[4],[]],[6,4,"new",[5],[]],[7,5,"new",[6],[]],[8,5,"new",[6],[]],[9,6,"new",[7],[]],[10,7,"new",[8],[]],[11,7,"new",[8],[]],[12,8,"new",[9],[]],[13,9,"new",[10],[]],[14,9,"new",[10],[]],[15,10,"new",[],[]]]'
goes_on "nine rounds" 9 "$(jq -c '.[:14] | map(.[3] |= map(select(. < 10)))' <<<"$turns")"
stops "ten rounds" "Ten rounds ended and the work does not pass yet." 10 "$turns"
goes_on "ten rounds, after the user let it go on" 10 "$turns" 2
finish
