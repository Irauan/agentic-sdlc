# The labels that the issue should have, given its record, separated by commas. docs/labels.md describes them.
  .work.all as $all
  | if .ended.how == "returned" then "lane:backlog,\(.ended.to)"
    elif $all.state == "passed" then "lane:build,build:reviewed"
    # Work that the whole issue sent back is being built again.
    elif (.tasks | length) > 1 and all(.work | to_entries[] | select(.key != "all"); .value.state == "joined") and ($all.step | IN("test", "build", "conflict") | not)
      then "lane:build,build:implemented"
    else "lane:build" end
