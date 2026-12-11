#!/usr/bin/env bash
# Write what the agent of a node receives, and print the path: prompt.sh <issue> <task or all> <node>. next.sh calls it.
# The file has everything that changes from one agent to the next, and points to the rest: the instructions of the node and the brief.
# It also writes the report for the agent to fill in, next to it, and makes the clean copy that verification uses.
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$here/record.sh"
[[ $# == 3 ]] || stop "Usage: prompt.sh <issue> <task or all> <node>"
issue=$1 task=$2 node=$3
record=$(read_record "$issue")
get() { jq -r --arg task "$task" --arg node "$node" '. as $run | .work[$task] as $work | ([$work.active[] | select(.node == $node)] | first) as $active | '"$1" <<<"$record" | tr -d '\r'; }
[[ $(get '$active != null') == true ]] || stop "The node $node of task $task is not running."
dir=$(record_dir "$issue")
plugin=$(cd "$here/../.." && pwd)
# The tools of an agent on Windows do not read paths like /c/folder.
if command -v cygpath >/dev/null; then plugin=$(cygpath -m "$plugin"); fi
head=$(task_head "$record" "$task")
mkdir -p "$dir/nodes" "$dir/evidence" "$dir/tools"
# Without a package of its own, npm goes up from this folder and installs in the user's repository.
[[ -e $dir/tools/package.json ]] || echo '{"private": true}' > "$dir/tools/package.json"
name=$dir/nodes/$task-$(get '$active.round')-$node

place=$(get '$work.worktree')
if [[ $node == verify ]]; then
  # A program that the verification before left running can hold its copy, which is then left behind.
  n=1; while [[ -e $dir/verify-$task-$n ]] && ! { git worktree remove --force "$dir/verify-$task-$n" 2>/dev/null && [[ ! -e $dir/verify-$task-$n ]]; }; do n=$((n+1)); done
  git worktree prune
  place=$dir/verify-$task-$n
  git worktree add -q --detach "$place" "$head" >&2
fi

if [[ $task != all ]]; then into=$(task_head "$record" all); else into=$(git rev-parse -q --verify origin/HEAD || get .base); fi
if [[ $task == all && $(get '.tasks | length') -gt 1 ]]; then
  work="The whole issue: the specification in \`$dir/spec.md\` and the design in \`$dir/design.md\`"
else
  work="The brief in \`$dir/briefs/$(get 'if $task == "all" then .tasks[0].number else $task end').md\`. Only if it misses something, look in \`$dir/spec.md\`, \`$dir/design.md\`, or the code"
fi

items=$(bash "$here/checklist.sh" "$issue" "$task" "$node")
{
  cat <<T
# $(get '$active.agent')

You do one job of a build loop, alone and in a single turn. Read \`$plugin/skills/build-loop/nodes/working-rules.md\` and then \`$plugin/skills/build-loop/nodes/$node.md\`, and do what they say with what follows.

- **Work:** $work.
- **Worktree:** \`$place\`$([[ $node == verify ]] && echo ", a clean copy of commit $head made for you" || echo ", on the branch \`$(get '$work.branch')\`, at commit $head").
- **Change so far:** \`git -C "$place" diff $(git merge-base "$into" "$head") $head\`
- **Evidence folder:** \`$dir/evidence\`
- **Tools folder:** \`$dir/tools\`
- **Report:** fill in \`$name.json\`, and check it with \`bash "$(cygpath -m "$here" 2>/dev/null || echo "$here")/report.sh" $issue $task $node "$name.json" check\` from the worktree.

## Locked tests

T
  get '[.locks[] | select($task == "all" or (.task | tostring) == $task)] as $locks | if $locks == [] then "None yet." else
    (reduce $locks[] as $lock ({}; .[$lock.task | tostring] = $lock) | .[] | "- Task \(.task): \(if .command then "`\(.command)`" else "no command" end)", (.checks | to_entries[] | "  - Manual check \(.key + 1): \(.value)")),
    ([$locks[].files[].path] | unique[] | "- `\(.)`") end'
  get 'select($active.reason != null) | "", "## Why you start", "", $active.reason'
  printf '\n## Open findings\n\n'
  get '[$active.findings[] as $n | .findings[] | select(.number == $n)] | if . == [] then "None." else .[]
    | "- **Finding \(.number):** \(.problem)", "  - Evidence: \(.evidence)", "  - Breaks: \(.breaks)", "  - Place: \(.place)", "  - Harm: \(.harm)" end'
  get '[.questions[] | select((.task | tostring) == $task and .answer != null)] | select(. != []) | "", "## What the user decided", "", (.[] | "- \(.reason)", "  - Answer: \(.answer)")'
  printf '\n## Checklist\n\nAnswer each of these once, and nothing else.\n\n'
  jq -r 'if . == [] then "It has no items. Leave the list empty." else .[] | "- `\(.item)`: \(.asks)" end' <<<"$items" | tr -d '\r'
} > "$name.md"
jq --arg task "$task" --arg node "$node" --argjson round "$(get '$active.round')" --arg commit "$([[ $node == test || $node == build ]] || echo "$head")" '
  {task: ($task | tonumber? // $task), round: $round, node: $node, result: "", commit: $commit, tokens: null,
   checklist: map({item, result: "", evidence: ""}), closed: [], departures: [], extra_files: [], missing: [], question: null, lock: null}' <<<"$items" | tr -d '\r' > "$name.json"
echo "$name.md"
