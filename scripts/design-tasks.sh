#!/usr/bin/env bash
# Read the commands and the tasks of a design ($2) in the format of docs/design.md, with the text they cite from its
# specification ($1). Prints JSON: {commands: {tests, architecture, start}, specification: [{kind, id, name}], tasks: [...]}, with
# null for a command that is none. The specification lists every requirement and scenario.
# Each task has: number, name, result, needs [number], files [{path, new, test}], large (text or null), interface [text],
# context [text], part_of [citation], checks [{text, citation or null}]
# A citation has: {kind (requirement or scenario), id ("8" or "8.1"), name, text}
# If it cannot read something, prints one line per problem instead and exits 1.
set -euo pipefail
[[ $# == 2 ]] || { echo "Usage: design-tasks.sh <spec file> <design file>" >&2; exit 2; }
out=$(jq -n --rawfile spec "$1" --rawfile design "$2" '
def lines: gsub("\r"; "") | split("\n") | map(sub("[ \t]+$"; ""));
def joined: join("\n") | gsub("^\n+|\n+$"; "");

# {"Requirement 8": {...}, "Scenario 8.1": {...}}
def citable:
  reduce lines[] as $l ({section: "", at: null, count: {}, found: {}};
    if $l | test("^## ") then .section = $l[3:] | .at = null
    elif .section == "Requirements" and ($l | test("^[0-9]+\\. \\*\\*.+?\\*\\* ")) then
      ($l | capture("^(?<n>[0-9]+)\\. \\*\\*(?<name>.+?)\\.?\\*\\* +(?<text>.*)$")) as $m
      | .at = "Requirement \($m.n)"
      | .found[.at] = {kind: "requirement", id: $m.n, name: $m.name, lines: [$m.text]}
    elif .section == "Acceptance scenarios" and ($l | test("^- \\*\\*.+ \\([0-9]+\\)\\*\\*$")) then
      ($l | capture("^- \\*\\*(?<name>.+) \\((?<n>[0-9]+)\\)\\*\\*$")) as $m
      | .count[$m.n] += 1
      | "\($m.n).\(.count[$m.n])" as $id
      | .at = "Scenario \($id)"
      | .found[.at] = {kind: "scenario", id: $id, name: $m.name, lines: []}
    elif .at then .found[.at].lines += [$l | sub("^  "; "")]
    else . end)
  | .found | map_values({kind, id, name, text: (.lines | joined)});

($spec | citable) as $cited
| def problem($m): .problems += ["- Task \(.tasks | length): \($m)"];
  def unreadable($l): problem("cannot read \"\($l)\".");
  def last(f): .tasks[-1] |= f;
  # Run f with the citation, or record why there is none.
  def cite($ref; $name; f):
    $cited[$ref] as $c
    | if $c == null then problem("\($ref) is not in the specification.")
      elif $c.name != $name then problem("\($ref) is named \"\($c.name)\" in the specification, not \"\($name)\".")
      else f end;
  def once($key; $value): if .tasks[-1] | has($key) then problem("has \"\(.part)\" more than once.") else last(.[$key] = $value) end;

  def part($l):
    ($l | capture("^- \\*\\*(?<name>[^*]+):\\*\\* *(?<rest>.*)$")) as $m
    | {"Interface": "interface", "Context": "context", "Part of": "part_of", "Check": "checks"}[$m.name] as $list
    | .part = $m.name
    | if $list and $m.rest == "" then once($list; [])
      elif $m.name == "Needs" and ($m.rest | test("^(none|[0-9]+(, [0-9]+)*)$")) then
        once("needs"; [$m.rest | scan("[0-9]+") | tonumber])
      elif $m.name == "Files" and ($m.rest | test("^(none|`[^`]+`( \\((new|test|new, test)\\))?(, `[^`]+`( \\((new|test|new, test)\\))?)*)$")) then
        once("files"; [$m.rest | scan("`([^`]+)`(?: \\(([a-z, ]+)\\))?")
          | {path: .[0], new: ((.[1] // "") | test("new")), test: ((.[1] // "") | test("test"))}])
      elif $m.name == "Large" and $m.rest != "" then once("large"; $m.rest)
      else unreadable($l) end;

  def item($l):
    ($l | sub("^  - +"; "")) as $text
    | if .part == "Interface" then last(.interface += [$text])
      elif .part == "Context" then last(.context += [$text])
      elif .part == "Part of" and ($text | test("^(Requirement|Scenario) [0-9.]+, .")) then
        ($text | capture("^(?<ref>[A-Za-z]+ [0-9.]+), (?<name>.+)$")) as $m
        | cite($m.ref; $m.name; last(.part_of += [$cited[$m.ref]]))
      elif .part == "Check" and ($text | test("^\\*\\*(Requirement|Scenario) [0-9.]+, .+?:\\*\\* .")) then
        ($text | capture("^\\*\\*(?<ref>[A-Za-z]+ [0-9.]+), (?<name>.+?):\\*\\* +(?<text>.+)$")) as $m
        | cite($m.ref; $m.name; last(.checks += [{text: $m.text, citation: $cited[$m.ref]}]))
      elif .part == "Check" and ($text | test("^(\\*\\*)?(Requirement|Scenario) [0-9]|^\\*\\*") | not) then
        last(.checks += [{text: $text, citation: null}])
      else unreadable($l) end;

  # The three lines under "- **Commands:**" of the Design section.
  def command($l):
    if $l | test("^  - \\*\\*(Tests|Architecture):\\*\\* (none|`[^`]+`)$|^  - \\*\\*Start:\\*\\* .") then
      ($l | capture("^  - \\*\\*(?<name>[A-Za-z]+):\\*\\* (?<value>.+)$")) as $m
      | .commands[$m.name | ascii_downcase] = (if $m.value == "none" then null elif $m.name == "Start" then $m.value else $m.value[1:-1] end)
    else .problems += ["- Commands: cannot read \"\($l)\"."] end;

  def finish:
    if (.tasks | length) == 0 then . else
      last(.result |= joined)
      | (.tasks[-1]) as $t
      | (if $t.result == "" then problem("does not say what exists when it is done.") else . end)
      | reduce (["needs", "Needs"], ["files", "Files"], ["interface", "Interface"], ["context", "Context"], ["checks", "Check"]) as [$k, $name]
          (.; if $t | has($k) | not then problem("has no \"\($name)\".") else . end)
      | reduce (["interface", "Interface"], ["context", "Context"], ["part_of", "Part of"], ["checks", "Check"]) as [$k, $name]
          (.; if $t[$k] == [] then problem("has nothing readable in \"\($name)\".") else . end)
    end;

  reduce ($design | lines[]) as $l ({in_tasks: false, in_commands: false, part: null, commands: {}, tasks: [], problems: []};
    if $l | test("^## ") then (if .in_tasks then finish else . end) | .in_tasks = ($l == "## Tasks") | .part = null
      | if .in_tasks and (.tasks | length) > 0 then .problems += ["- \"## Tasks\" appears more than once."] else . end
    elif (.in_tasks | not) then
      if $l | test("^- \\*\\*Commands:\\*\\*$") then .in_commands = true
      elif .in_commands and ($l | test("^  - ")) then command($l)
      elif $l == "" then . else .in_commands = false end
    elif $l | test("^### [0-9]+\\. .") then
      finish
      | ($l | capture("^### (?<n>[0-9]+)\\. +(?<name>.+)$")) as $m
      | .part = null
      | .tasks += [{number: ($m.n | tonumber), name: $m.name, result: []}]
      | if .tasks[-1].number != (.tasks | length) then problem("has the number \($m.n); number the tasks from 1, in order.") else . end
    elif (.tasks | length) == 0 then (if $l == "" then . else .problems += ["- Before the first task: cannot read \"\($l)\"."] end)
    elif $l | test("^#") then unreadable($l)
    elif $l | test("^- \\*\\*[^*]+:\\*\\*") then part($l)
    elif .part == null then last(.result += [$l])
    elif $l == "" then .
    elif $l | test("^  - ") then item($l)
    else unreadable($l) end)
  | (if .in_tasks then finish else . end)
  | if .tasks == [] and .problems == [] then .problems = ["- The design has no task under \"## Tasks\"."] else . end
  | reduce ("Tests", "Architecture", "Start") as $name (.;
      if .commands | has($name | ascii_downcase) then . else .problems += ["- Commands: has no \"\($name)\"."] end)
  | if .problems == [] then {commands, specification: [$cited[] | {kind, id, name}], tasks: .tasks | map({number, name, result, needs, files, large, interface, context, part_of: (.part_of // []), checks})}
    else {problems} end
')
out=${out//$'\r'/}
if jq -e 'has("problems")' >/dev/null <<<"$out"; then jq -r '.problems[]' <<<"$out" | tr -d '\r'; exit 1; fi
printf '%s\n' "$out"
