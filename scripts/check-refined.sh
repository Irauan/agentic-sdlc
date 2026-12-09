#!/usr/bin/env bash
# Check that an issue body (stdin) follows the refined format in docs/refinement.md for a playbook ($1: feature or bug).
# Prints one line per problem and exits 1 if there is any. Checks structure only, not content.
set -euo pipefail
playbook=${1:-}
tr -d '\r' | awk -v playbook="$playbook" '
function fail(msg) { print "- " msg; bad = 1 }
function close_scenario() {
  if (scenario != "" && (!when || !then)) fail("Scenario \"" scenario "\" needs a \"- **WHEN**\" line and a \"- **THEN**\" line.")
  scenario = ""; when = 0; then = 0
}
function close_requirement() {
  close_scenario()
  if (requirement != "" && !scenarios) fail("Requirement \"" requirement "\" has no \"#### Scenario:\".")
  requirement = ""; scenarios = 0
}
function close_section() {
  close_requirement()
  if (section != "" && !content[section]) fail("Section \"" section "\" is empty; omit a section that does not apply.")
}
BEGIN {
  allowed["Story"]; allowed["Context"]; allowed["Scope"]; allowed["Out of scope"]; allowed["Requirements"]
  allowed["Reproduction"]; allowed["Dependencies"]; allowed["Decisions"]
}
/^## / {
  close_section()
  section = substr($0, 4); sub(/[ \t]+$/, "", section)
  if (!(section in allowed)) fail("Unknown section \"" section "\".")
  if (section in seen) fail("Section \"" section "\" appears more than once.")
  seen[section] = 1
  next
}
/^### / {
  close_requirement()
  content[section] = 1
  if (section != "Requirements" || $0 !~ /^### Requirement: [^ ]/) fail("Unexpected heading \"" $0 "\"; only \"### Requirement: <name>\" under Requirements.")
  else { requirement = substr($0, 18); requirements++ }
  next
}
/^#### / {
  close_scenario()
  if (requirement == "" || $0 !~ /^#### Scenario: [^ ]/) fail("Unexpected heading \"" $0 "\"; only \"#### Scenario: <name>\" under a requirement.")
  else { scenario = substr($0, 16); scenarios++ }
  next
}
/[^ \t]/ {
  if (section == "") { fail("Text before the first section: \"" $0 "\"."); next }
  content[section] = 1
  if (section == "Story" && /\*\*As a\*\*/ && /\*\*I want\*\*/ && /\*\*so that\*\*/) story = 1
  if (scenario != "" && /^- \*\*WHEN\*\* [^ ]/) when = 1
  if (scenario != "" && /^- \*\*THEN\*\* [^ ]/) then = 1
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
  if ("Requirements" in seen && !requirements) fail("Requirements has no \"### Requirement: <name>\".")
  if (playbook == "bug") {
    if (!("Reproduction" in seen)) fail("Missing section \"Reproduction\" for a bug.")
    else for (k in repro) if (!repro[k]) fail("Reproduction needs a \"- **" k ":**\" line.")
  } else if ("Reproduction" in seen) fail("Section \"Reproduction\" is only for bugs.")
  exit bad
}
'
