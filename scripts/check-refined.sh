#!/usr/bin/env bash
# Check that a specification (stdin) follows the refined format in docs/refinement.md for a playbook ($1: feature or bug).
# Prints one line per problem and exits 1 if there is any. Checks structure only, not content.
set -euo pipefail
playbook=${1:-}
tr -d '\r' | awk -v playbook="$playbook" '
function fail(msg) { print "- " msg; bad = 1 }
function close_scenario() {
  if (scenario != "" && (!when || !then)) fail("Scenario \"" scenario "\" needs an indented \"- **WHEN**\" line and an indented \"- **THEN**\" line.")
  scenario = ""; when = 0; then = 0
}
function close_section() {
  close_scenario()
  if (section != "" && !content[section]) fail("Section \"" section "\" is empty; omit a section that does not apply.")
}
BEGIN {
  allowed["Story"]; allowed["Context"]; allowed["Scope"]; allowed["Out of scope"]; allowed["Requirements"]
  allowed["Acceptance scenarios"]
  allowed["Reproduction"]; allowed["Dependencies"]
}
/^## / {
  close_section()
  section = substr($0, 4); sub(/[ \t]+$/, "", section)
  if (section == "Decisions") fail("Section \"Decisions\" is no longer used; move its content into the requirements, Scope, Out of scope, or Context.")
  else if (!(section in allowed)) fail("Unknown section \"" section "\".")
  if (section in seen) fail("Section \"" section "\" appears more than once.")
  seen[section] = 1
  next
}
/^####? / {
  content[section] = 1
  if (!/^### Requirement:/ && !/^#### Scenario:/) fail("Unexpected heading \"" $0 "\"; only \"## \" sections.")
  else if (!old) {
    old = 1
    fail("Old format: list the requirements as \"1. **Name.** Text\" and move the scenarios to \"## Acceptance scenarios\" as \"- **Name (1)**\", with the requirement number.")
  }
  next
}
/[^ \t]/ {
  if (section == "") { fail("Text before the first section: \"" $0 "\"."); next }
  content[section] = 1
  if (section == "Story" && /\*\*As a\*\*/ && /\*\*I want\*\*/ && /\*\*so that\*\*/) story = 1
  if (section == "Requirements" && !old && /^[^ \t]/) {
    if (!/^[0-9]+\. \*\*[^* ][^*]*\*\* +[^ ]/) fail("Requirement \"" $0 "\" must be a numbered item with a bold name and text, as in \"1. **Name.** Text\".")
    else if ($0 + 0 != requirements + 1) fail("Requirement \"" $0 "\" should be number " requirements + 1 "; number the list from 1, in order.")
    requirements++
  }
  if (section == "Acceptance scenarios") {
    if (/^[^ \t]/) {
      close_scenario()
      scenario = $0; scenarios++
      if (/^- \*\*[^* ].* \([0-9]+\)\*\*[ \t]*$/) {
        match($0, /\([0-9]+\)\*\*[ \t]*$/)
        cited[scenarios] = substr($0, RSTART + 1) + 0
        scenario = substr($0, 5, RSTART - 6)
        name[scenarios] = scenario
      } else fail("Scenario \"" $0 "\" must be a bold name with the number of its requirement, as in \"- **Name (1)**\".")
    }
    else if (/^[ \t]+- \*\*WHEN\*\* +[^ ]/) when = 1
    else if (/^[ \t]+- \*\*THEN\*\* +[^ ]/) then = 1
  }
  if (section == "Reproduction") for (k in repro) if (index($0, "- **" k ":**") == 1) repro[k] = 1
  if (/(^|[^A-Za-z])(TBD|TODO)([^A-Za-z]|$)/) fail("Open marker left: \"" $0 "\".")
}
BEGIN { repro["Steps"] = 0; repro["Expected"] = 0; repro["Actual"] = 0; repro["Environment"] = 0 }
END {
  close_section()
  if (playbook != "feature" && playbook != "bug") { print "- Unknown playbook \"" playbook "\"; expected feature or bug."; exit 1 }
  n = split("Story|Context|Scope|Requirements", req, "|")
  for (i = 1; i <= n; i++) if (!(req[i] in seen)) fail("Missing section \"" req[i] "\".")
  if ("Story" in seen && !story) fail("Story needs one line with **As a** <role>, **I want** <behavior>, **so that** <benefit>.")
  if (content["Requirements"] && !requirements && !old) fail("Requirements has no \"1. **Name.** Text\" item.")
  if (requirements > 10) fail("The spec has " requirements " requirements; a story has at most 10. Split it into smaller stories.")
  if (content["Acceptance scenarios"] && !scenarios && !old) fail("Acceptance scenarios has no \"- **Name (1)**\" item.")
  if (!old) for (i = 1; i <= scenarios; i++) if (i in cited && (cited[i] < 1 || cited[i] > requirements)) fail("Scenario \"" name[i] "\" cites requirement " cited[i] ", which is not in the list.")
  if (playbook == "bug") {
    if (!scenarios && !old) fail("A bug needs a scenario under \"## Acceptance scenarios\" that fails today and passes once it is fixed.")
    if (!("Reproduction" in seen)) fail("Missing section \"Reproduction\" for a bug.")
    else for (k in repro) if (!repro[k]) fail("Reproduction needs a \"- **" k ":**\" line.")
  } else if ("Reproduction" in seen) fail("Section \"Reproduction\" is only for bugs.")
  exit bad
}
'
