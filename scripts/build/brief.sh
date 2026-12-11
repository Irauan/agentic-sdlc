#!/usr/bin/env bash
# Write one brief per task, the same for its four nodes: brief.sh <issue>. Each has the task as the design has it, with the
# full text of the requirements and scenarios that it cites, and nothing of the other tasks.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/record.sh"
[[ $# == 1 ]] || stop "Usage: brief.sh <issue>"
record=$(read_record "$1")
dir=$(record_dir "$1")/briefs
rm -rf "$dir"
mkdir -p "$dir"
for number in $(jq '.tasks[].number' <<<"$record" | tr -d '\r'); do
  jq -r --argjson number "$number" '
    def list: map("- \(.)") | join("\n");
    def title: "\(if .kind == "requirement" then "Requirement" else "Scenario" end) \(.id), \(.name)";
    def command: if . == null then "none" else "`\(.)`" end;
    .commands as $commands | .tasks[] | select(.number == $number)
    | "# Task \(.number). \(.name)", "", .result, "",
      "- **Needs:** \(if .needs == [] then "none" else "\(.needs | map(tostring) | join(", ")), already in the branch" end)",
      "- **Files:** \(if .files == [] then "none" else .files | map("`\(.path)`" + ([if .new then "new" else empty end, if .test then "test" else empty end] | if . == [] then "" else " (\(join(", ")))" end)) | join(", ") end)",
      (select(.large != null) | "- **Large:** \(.large)"),
      "", "## Interface", "", "How the result is used from outside.", "", (.interface | list),
      "", "## Context", "", "Facts and decisions that the work depends on.", "", (.context | list),
      "", "## What it completes", "", "The task is done only when each of these is true and proved.",
      (.checks[] | "", if .citation == null then "### Check", "", .text else "### \(.citation | title)", "", .citation.text, "", "**How to check it:** \(.text)" end),
      (select(.part_of != []) | "", "## What it only contributes to", "", "A later task completes these. Do not contradict them. It is not a fail that they are still incomplete.",
        (.part_of[] | "", "### \(title)", "", .text)),
      "", "## Commands", "", "From the root of the repository:", "",
      "- **Full test suite:** \($commands.tests | command)", "- **Architecture tests:** \($commands.architecture | command)", "- **Start the product:** \($commands.start // "none")"
  ' <<<"$record" | tr -d '\r' > "$dir/$number.md"
done
