#!/usr/bin/env bash
# Lock the tests that a commit has: lock.sh <issue> <task or all> <lock file> [check]. docs/build.md describes the lock file.
# With "check", it only says whether the tests can be locked.
# Exits 1 and changes nothing when something is missing, such as the reason to lock a task again.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/record.sh"
[[ $# == 3 || ( $# == 4 && $4 == check ) ]] || stop "Usage: lock.sh <issue> <task or all> <lock file> [check]"
issue=$1 task=$2
[[ -n ${4:-} ]] || hold_record "$issue"
record=$(read_record "$issue")
head=$(task_head "$record" "$task")
lock=$(jq -ce 'if type == "object" and (.files | type == "array" and all(type == "string" and . != "")) then . else empty end' "$3" 2>/dev/null) \
  || stop "The lock file is not a JSON object with a list of files."

commit=$(jq -r '.commit // empty' <<<"$lock" | tr -d '\r')
[[ $commit =~ ^[0-9a-f]{40}$ ]] && git merge-base --is-ancestor "$commit" "$head" 2>/dev/null || stop "The commit \"$commit\" is not on the branch of task $task."
checks=$(commit_checks "$commit")

files='[]'
while IFS= read -r path; do
  hash=null
  if git cat-file -e "$commit:$path" 2>/dev/null; then hash="\"$(git show "$commit:$path" | text_hash)\""; fi
  files=$(jq -c --arg path "$path" --argjson hash "$hash" '. + [{path: $path, hash: $hash}]' <<<"$files")
done < <(jq -r '.files[]' <<<"$lock" | tr -d '\r')

result=$(printf '%s\n' "$record" "$lock" "$files" | jq -s --arg task "$task" --arg checks "$checks" --arg checks_hash "$(printf '%s' "$checks" | text_hash)" '
  .[0] as $run | .[1] as $lock | .[2] as $files
  | [$run.locks[] | select((.task | tostring) == $task)] as $earlier
  # A file that any task locked is protected from every task.
  | [$files[].path as $path | $run.locks[] | select(any(.files[]; .path == $path)) | "Task \(.task) already locked \($path)"] as $taken
  | (if $taken != [] then $taken[0] elif $earlier != [] then "Task \($task) already has locked tests" else null end) as $again
  | (reduce ($earlier[].files[], $files[]) as $file ({}; .[$file.path] = $file.hash) | any(.[]; . != null)) as $automated
  | ($checks | split("\n") | map(select(. != ""))) as $checks
  | def text: type == "string" and test("[^ \t\n]");
  [
    (select($files == [] and $checks == []) | "There is no test file and no \"Check:\" line in the message of the commit."),
    (select($automated and ($lock.command | text | not)) | "The command that runs the locked tests is missing."),
    ($files[] | select(.hash == null) | .path as $path | select(any($run.locks[].files[]; .path == $path) | not) | "The commit does not have the file \($path)."),
    (if $again == null then empty else
      (select($lock.reason | text | not) | "\($again); say the reason to lock again."),
      (select($lock.supported_by as $by | any($run.tasks[].checks[].citation; . != null and "\(.kind)-\(.id)" == $by) | not)
        | "\($again); say the requirement or scenario that supports the change, as in \"requirement-8\"."),
      (($earlier[-1].checks // []) - $checks - [$lock.corrections[]?.old] | .[] | "The manual check \"\(.)\" is no longer in the commit, and no correction names it.")
    end),
    ($lock.corrections[]? | select([.what, .old, .new] | all(text) | not) | "A correction needs \"what\", \"old\", and \"new\".")
  ] as $problems
  | if $problems != [] then {problems: $problems}
    else $run | .locks += [{task: ($task | tonumber? // $task), commit: $lock.commit, command: $lock.command, files: $files, checks: $checks, checks_hash: $checks_hash,
        reason: $lock.reason, supported_by: $lock.supported_by, corrections: ($lock.corrections // [])}] end')
if jq -e 'has("problems")' >/dev/null <<<"$result"; then jq -r '.problems[]' <<<"$result" | tr -d '\r' >&2; exit 1; fi
[[ -n ${4:-} ]] || save_record "$issue" "$result"
