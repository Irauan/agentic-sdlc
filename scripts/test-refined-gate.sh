#!/usr/bin/env bash
# Self-check for refined-gate.sh: run with `bash scripts/test-refined-gate.sh`.
set -uo pipefail
gate="$(dirname "$0")/refined-gate.sh"
fails=0
# Never reach GitHub: an edit reads the issue in $GH_ISSUE and its documents in $GH_DOCS, or fails to read one
# that is empty, which blocks it. Comments go to $GH_LOG.
GH_LOG=$(mktemp); trap 'rm -f "$GH_LOG"' EXIT; export GH_LOG
gh() {
  case "$2 $3" in
    view*) [[ $* != *comments* && -n ${GH_ISSUE:-} ]] && echo "$GH_ISSUE" ;;
    "artifact list") [[ -n ${GH_DOCS:-} ]] && echo "$GH_DOCS" ;;
    comment*) echo "$*" >>"$GH_LOG" ;;
  esac
}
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
export GH_ISSUE GH_DOCS
add='gh issue edit 5 --remove-label backlog:intake --add-label backlog:refined'
issue() { jq -n --arg s "$1" '{state:$s,labels:[{name:"playbook:feature"}]}'; } # issue <state>
docs() { jq -n '$ARGS.positional as $a | [range(0; $a | length; 2) as $i | {name:$a[$i],body:$a[$i+1]}]' --args "$@"; } # docs [<name> <body>]...
said() { # said <name> <text>: the last comment has the text
  if grep -qF -- "$2" "$GH_LOG"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails+1)); fi
}
spec=$'## Story\n\n**As a** a, **I want** b, **so that** c.\n\n## Context\n\nx\n\n## Scope\n\n- x\n\n## Requirements\n\n1. **A.** b'
design=$'## Design\n\nx\n\n## Tasks\n\n1. **A.** b'
GH_ISSUE=$(issue OPEN)
GH_DOCS=$(docs spec.md "$spec")
expect allow "valid spec.md" "$add"
expect allow "valid spec.md, with the body set in the same command" 'gh issue edit 5 --body x --add-label backlog:refined'
expect allow "documents listed in the same command" "gh issue artifact list 5 && $add"
expect block "document written in the same command" "gh issue artifact edit 5 1 --body-file s.md && $add"
# The issue read here is valid, so these block only because the hook cannot tell which single issue to check.
label='--add-label backlog:refined'
expect block "two edits in one command" "gh issue edit 6 $label; gh issue edit 4 $label"
expect block "two edits on separate lines" "gh issue edit 6 $label
gh issue edit 4 $label"
expect block "several issues in one edit" "gh issue edit 6 4 $label"
expect block "another issue after the flags" "gh issue edit 6 $label 4"
expect block "another issue after a quoted value" "gh issue edit 6 $label --body \"a \\\"b\\\" c\" 4"
expect block "flag before the number" "gh issue edit -R owner/repo 4 $label"
expect block "repository before edit" "gh issue -R owner/repo edit 4 $label"
expect block "numbers from xargs" "echo 6 4 | xargs gh issue edit $label"
expect allow "repository after the number" "gh issue edit 4 -R owner/repo $label"
expect allow "quoted values and an issue link" "gh issue edit 'https://github.com/o/r/issues/4' --title \"a \\\"b\\\" 4\" --add-label='backlog:refined'"
expect allow "redirected and chained" "cd x && gh issue edit 4 $label 2>&1 | tail -n 4; echo 4"
expect allow "followed by a read on the next line" "gh issue edit 4 $label
gh issue view 4"
expect allow "PowerShell line continuation" "gh issue edit 4 \`
  $label"
GH_DOCS=$(docs design.md "$design" spec.md "$spec")
expect allow "valid spec.md after another document" "$add"
GH_DOCS=
expect block "documents that cannot be read" "$add"
GH_DOCS="Work with GitHub issues."
expect block "documents read with an old gh that prints help" "$add"
if [[ -s $GH_LOG ]]; then echo "FAIL nothing should be commented yet"; fails=$((fails+1)); fi
GH_DOCS=$(docs)
expect block "no documents" "$add"
said "comment says spec.md is missing" "no document named spec.md"
GH_DOCS=$(docs design.md "$spec" Spec.md "$spec")
expect block "no document with the exact name" "$add"
GH_DOCS=$(docs spec.md "$spec" spec.md "$spec")
expect block "repeated spec.md" "$add"
said "comment says spec.md is repeated" "2 documents named spec.md"
GH_DOCS=$(docs spec.md "Intake notes.")
expect block "malformed spec.md" "$add"
said "comment lists the problems" 'Missing section "Story"'
GH_DOCS=$(docs spec.md "$spec"$'\n\n'"$design")
expect block "spec.md that also holds the design" "$add"
GH_ISSUE=$(issue CLOSED)
GH_DOCS=$(docs)
expect allow "closed parent of a split without spec.md" "$add"
exit $fails
