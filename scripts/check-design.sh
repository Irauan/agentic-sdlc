#!/usr/bin/env bash
# Check what keeps a design from being ready and needs no judgment: check-design.sh <spec file> <design file>.
# Run it in the repository of the design. Prints one line per problem, and exits 1 when there is any. It also prints the reason of
# each task over the limits of docs/design.md, which is not a problem.
set -euo pipefail
[[ $# == 2 ]] || { echo "Usage: check-design.sh <spec file> <design file>" >&2; exit 2; }
plan=$(bash "$(dirname "${BASH_SOURCE[0]}")/design-tasks.sh" "$1" "$2") || { echo "$plan"; exit 1; }
root=$(git rev-parse --show-toplevel)
missing=$(jq -r '[.tasks[].files[].path] | unique[]' <<<"$plan" | tr -d '\r' | while IFS= read -r path; do
  [[ -e $root/$path ]] || printf '%s\n' "$path"
done | jq -Rn '[inputs | sub("\r$"; "")]')

printf '%s\n' "$plan" "$missing" | jq -rs '
  .[0] as $plan | .[1] as $missing | $plan.tasks as $tasks
  | def title: "\(if .kind == "requirement" then "Requirement" else "Scenario" end) \(.id), \(.name)";
    def named: "Task \(.number), \(.name),";
    # The tasks that depend on one, directly or through another.
    def unblocked: . as $number | {found: [], next: [$number]}
      | until(.next == []; .next as $next | ([$tasks[] | select(any(.needs[]; IN($next[]))) | .number] - .found | unique) as $new | {found: (.found + $new), next: $new}) | .found | length;
    (reduce $tasks[] as $task ({}; .[$task.number | tostring] = ($task.number | unblocked))) as $unblocks
  | [
    ($plan.specification[] | . as $item | [$tasks[] | select(any(.checks[]; .citation != null and .citation.kind == $item.kind and .citation.id == $item.id)) | .number]
      | if length == 0 then "\($item | title): no task completes it." elif length > 1 then "\($item | title): tasks \(map(tostring) | join(" and ")) complete it, and only one can." else empty end),
    ($tasks[] | . as $task | .part_of[] | . as $item
      | select(any($tasks[]; .number <= $task.number and any(.checks[]; .citation != null and .citation.kind == $item.kind and .citation.id == $item.id)))
      | "\($task | named) contributes to \($item | title), and no later task completes it."),
    ($tasks[] | . as $task | .needs[] | select(. >= $task.number) | "\($task | named) needs task \(.), which does not come before it."),
    ($tasks[] | . as $task | .files[] | select(.new | not) | .path as $path
      | select(($missing | index([$path])) and (any($tasks[]; .number < $task.number and any(.files[]; .new and .path == $path)) | not))
      | "\($task | named) has the file \($path), which does not exist and is not marked as new."),
    ($tasks[] | select(.large == null) | ([.files[] | select(.test | not)] | length) as $files | ([.checks[] | select(.citation != null)] | length) as $completed
      | (select($files > 3) | "\(named) touches \($files) files, and the limit is 3. Split it, or say why in \"Large\"."),
        (select($completed > 5) | "\(named) completes \($completed) requirements and scenarios, and the limit is 5. Split it, or say why in \"Large\".")),
    # The first task that is not the one that unblocks the most, among those whose needs come before.
    (first(range($tasks | length) as $at | $tasks[$at] as $task
      | [range($at) | . + 1] as $before
      | ($tasks[$at:] | map(select(.needs - $before == [])) | max_by([$unblocks[.number | tostring], -.number])) as $best
      | select($best != null and (($task.needs - $before) == []) and $unblocks[$best.number | tostring] > $unblocks[$task.number | tostring])
      | "\($best | named) unblocks \($unblocks[$best.number | tostring]) tasks, so it comes before \($task | named | rtrimstr(",")), which unblocks \($unblocks[$task.number | tostring])."))
  ] as $problems
  | ($problems[] | "- \(.)"), ($tasks[] | select(.large != null) | "\(named) is large: \(.large)"),
    (if $problems == [] then empty else "problems" end)' | tr -d '\r' | awk '/^problems$/ { bad = 1; next } { print } END { exit bad }'
