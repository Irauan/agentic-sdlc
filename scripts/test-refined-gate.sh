#!/usr/bin/env bash
# Self-check for refined-gate.sh: run with `bash scripts/test-refined-gate.sh`.
set -uo pipefail
gate="$(dirname "$0")/refined-gate.sh"
fails=0
# Never reach GitHub: an edit reads the issue in $GH_ISSUE, or fails to read it when that is empty, which blocks it.
gh() { [[ -n ${GH_ISSUE:-} && $2 == view ]] && echo "$GH_ISSUE"; }
export -f gh
expect() { # expect <allow|block> <name> <command>
  jq -n --arg c "$3" '{tool_input:{command:$c}}' | bash "$gate" >/dev/null 2>&1
  case $? in 0) got=allow ;; 2) got=block ;; *) got=error ;; esac
  if [[ $got == "$1" ]]; then echo "ok   $2"; else echo "FAIL $2 (expected $1, got $got)"; fails=$((fails+1)); fi
}
expect allow "create whose body mentions the label" 'gh issue create --title x --body "pulls `backlog:refined`" --label backlog:intake'
expect allow "create with a heredoc body that mentions the label" 'cat > b.md <<X
pulls backlog:refined
X
gh issue create --title x --body-file b.md --label "lane:backlog,backlog:intake"'
expect allow "comment that mentions the label" 'gh issue comment 5 --body "now in backlog:refined"'
expect allow "edit whose body mentions the label" 'gh issue edit 5 --body "after backlog:refined"'
expect allow "edit that removes the label" 'gh issue edit 5 --remove-label backlog:refined'
expect allow "edit that moves the issue to designed" 'gh issue edit 5 --remove-label backlog:refined --add-label backlog:designed'
expect allow "edit that moves the issue to designed, added first" 'gh issue edit 5 --add-label "backlog:designed" --remove-label "backlog:refined"'
expect allow "edit that returns the issue to intake" 'gh issue edit 5 --remove-label backlog:refined --add-label backlog:intake'
expect allow "list by label" 'gh issue list --label backlog:refined'
expect block "create with --label" 'gh issue create --title x --label backlog:refined'
expect block "create with a quoted list" 'gh issue create --title x --label "lane:backlog, backlog:refined"'
expect block "create with an unquoted list" 'gh issue create --title x --label lane:backlog,backlog:refined'
expect block "create with -l" "gh issue create --title x -l 'backlog:refined'"
expect block "create with --label=" 'gh issue create --title x --label=lane:backlog,"backlog:refined"'
expect block "create with a later label" 'gh issue create --label lane:backlog --label backlog:refined'
expect block "edit with --add-label" 'gh issue edit 5 --remove-label backlog:intake --add-label backlog:refined'
expect block "edit with a line continuation" 'gh issue edit 5 --add-label \
  backlog:refined'
expect block "edit with the label in a variable" 'l=backlog:refined; gh issue edit 5 --add-label "$l"'
expect block "edit that sets body and label" 'gh issue edit 5 --body-file b.md --add-label backlog:refined'
export GH_ISSUE
add='gh issue edit 5 --remove-label backlog:intake --add-label backlog:refined'
issue() { jq -n --arg s "$1" --arg b "$2" '{state:$s,body:$b,labels:[{name:"playbook:feature"}]}'; } # issue <state> <body>
spec=$'## Story\n\n**As a** a, **I want** b, **so that** c.\n\n## Context\n\nx\n\n## Scope\n\n- x\n\n## Requirements\n\n1. **A.** b'
design=$'\n\n## Design\n\nx\n\n## Tasks\n\n1. **A.** b'
GH_ISSUE=$(issue OPEN "$spec")
expect allow "open issue with a refined body" "$add"
GH_ISSUE=$(issue OPEN "Intake notes.")
expect block "open issue with an intake body" "$add"
GH_ISSUE=$(issue OPEN "$spec$design")
expect block "open issue with a leftover design" "$add"
GH_ISSUE=$(issue CLOSED "Intake notes.")
expect allow "closed parent of a split with an intake body" "$add"
GH_ISSUE=$(issue CLOSED "$spec$design")
expect allow "closed parent of a split with a leftover design" "$add"
exit $fails
