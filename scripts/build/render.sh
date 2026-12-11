#!/usr/bin/env bash
# Write build.md, the record for people, from the data of the run: render.sh <issue>. docs/build.md describes its sections.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 1 ]] || stop "Usage: render.sh <issue>"
file=$(record_dir "$1")/build.md
read_record "$1" | jq -r --rawfile done "$here/../../docs/definition-of-done.md" '
  . as $run
  | def line: tostring | gsub("\r"; "") | gsub("\\s*\n\\s*"; " ");
    def section($title; rows): "", "## \($title)", "", ([rows] | if . == [] then "None." else .[] end);
    def name: if . == "all" then "Whole issue" else "Task \(.)" end;
    def where: if type == "object" then "\(.task | name), round \(.round), run \(.run)" else . end;
    def origins: {new: "new", fix: "introduced by a fix", missed: "missed earlier", unknown: "unknown origin"};
    def short: if . == null then "none" else .[:7] end;
    # Problems that existed in the first round of a task: its own from round 1, and older ones that it found. For the whole issue,
    # everything that the tasks left.
    def existed($task): .introduced != "unknown" and (
      if $task == "all" and ($run.tasks | length) > 1 then .found.task == "all" and (.introduced == "before" or .introduced.task != "all")
      elif .introduced == "before" then .found.task == $task
      else .introduced.task == $task and .introduced.round == 1 end);
    ([$run.tasks[].number, "all"] | map(. as $task | select(any($run.runs[]; .task == $task)))) as $tasks
  | "# Build of issue \(.issue)", "",
    (if .ended == null then (if .work.all.state == "passed" then "Passed." else "In progress." end)
     elif .ended.finished then "Passed. Ended with: \(.ended.how)."
     else "Not finished. Ended with: \(.ended.how)." end),
    "", "## How well the loop worked", "",
    (if $tasks == [] then "None." else
      "| Task | Round | Nodes | Found | Introduced by a fix | Missed earlier | Unknown origin | New |", "|---|---|---|---|---|---|---|---|",
      ($tasks[] as $task | [.runs[] | select(.task == $task)] | group_by(.round)[] | .[0].round as $round
        | [$run.findings[] | select(.found.task == $task and .found.round == $round)] as $found
        | def count($origin): [$found[] | select(.origin == $origin)] | length;
        "| \($task) | \($round) | \(map(.node) | join(", ")) | \($found | length) | \(count("fix")) | \(count("missed")) | \(count("unknown")) | \(count("new")) |"),
      "",
      ($tasks[] as $task | [.findings[] | select(existed($task))] as $old
        | "- **\($task | name):** " + (if $old == [] then "no known problem existed in round 1."
          else "\([$old[] | select(.found.task == $task and .found.round == 1)] | length) of the \($old | length) problems that existed in round 1 were found in it." end))
    end),
    section("Run";
      "- **Feature branch:** `\(.branch)`, from commit \(.base)", "- **Pull request:** \(.pull_request // "none")",
      "- **Started:** \(.started_at)", "- **Last update:** \(.updated_at)", "- **Ended:** \(.ended.at // "not yet")",
      "- **Tasks at the same time:** \(.slots)"),
    section("Definition of done";
      ([.runs[] | select(.task == "all")] | reduce .[] as $r ({}; . + {($r.node): $r})) as $last
      | ($done | gsub("\r"; "") | split("\n")[] | capture("^(?<n>[0-9]+)\\. (?<text>.+)$")) as $item
      | ([$last[].checklist[] | select(.item == "done-\($item.n)")] | first) as $answer
      | ([.findings[] | select(.status == "") | .number]) as $open
      | "\($item.n). \($item.text) " + (if $item.n == "7" then (if $open == [] then "**pass:** no finding is open." else "**fail:** open findings: \($open | map(tostring) | join(", "))." end)
        elif $answer == null then "**Not checked yet.**" else "**\($answer.result):** \($answer.evidence | line)" end)),
    (if .commands.architecture == null then "", "The architecture was not checked, since the repository has no architecture tests." else empty end),
    section("Findings"; .findings[]
      | "### Finding \(.number): \(.problem | line)", "",
        "- **Status:** \(if .status == "" then "open" else "\(.status), by run \(.status_run): \(.status_evidence | line)" end)",
        "- **Evidence:** \(.evidence | line)", "- **Breaks:** \(.breaks | line)", "- **Place:** \(.place | line)", "- **Harm:** \(.harm | line)",
        "- **Found in:** \(.found | where)", "- **Introduced in:** \(.introduced | where)", "- **Origin:** \(origins[.origin])",
        "- **Sent to:** \(.sent_to), \(.attempts) attempts" + (if .again == [] then "" else ", came back in run \(.again | map(tostring) | join(", "))" end), ""),
    section("Locked tests"; .locks[]
      | "- **\(.task | name), commit \(.commit | short):** \(if .command then "run with `\(.command)`" else "no automated test" end)" + (if .reason == null then "" else ". Changed because: \(.reason | line)" end),
        (.files[] | "  - `\(.path)`: \(.hash // "deleted")"), (.checks[] | "  - Manual check: \(line)"),
        (select(.checks != []) | "  - Hash of the manual checks: \(.checks_hash)")),
    section("Corrected tests"; .locks[] | select(.corrections != [])
      | "- **\(.task | name), commit \(.commit | short):** \(.reason | line) Supported by \(.supported_by).",
        (.corrections[] | "  - \(.what | line): expected \(.old | line), now \(.new | line)")),
    section("Departures from the design"; .runs[] | . as $r | .departures[] | "- **\($r.task | name), run \($r.number):** \(.what | line) Why: \(.why | line)"),
    section("Missing from the briefs"; .runs[] | . as $r
      | (.missing[] | "- **\($r.task | name), run \($r.number):** \(.what | line) Found in: \(.where | line)"),
        (.extra_files[] | "- **\($r.task | name), run \($r.number):** changed `\(.)`, which the brief does not name.")),
    section("Tests that already failed"; [.runs[].failures[] | select(.before == true) | .test] | unique[] | "- \(line)"),
    section("Questions to the user"; .questions[]
      | "- **\(.task | name), question \(.number) (\(.kind)):** \(.reason | line)", "  - Evidence: \(.evidence | line)", "  - Recommended: \(.recommendation | line)", "  - Answer: \(.answer // "none yet" | line)"),
    section("Runs"; .runs[]
      | "### Run \(.number): \(.task | name), round \(.round), \(.node)", "",
        "- **Result:** \(.result)", "- **Commit:** \(.commit)", "- **Tokens:** \(.tokens // "not reported")", "- **Time:** \(.started_at) to \(.ended_at)",
        "- **Findings received:** \(if .received == [] then "none" else .received | map(tostring) | join(", ") end)",
        "- **Checklist:**\(if .checklist == [] then " no items" else "" end)",
        (.checklist[] | "  - `\(.item)`: \(.result). \(.evidence | line)" + (if .result == "fail" and .finding != null then " Finding \(.finding)." else "" end)), "")
' | tr -d '\r' | cat -s > "$file.new"
mv -f "$file.new" "$file"
