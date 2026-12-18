#!/usr/bin/env bash
# Self-check for memory-save.sh: run with `bash scripts/test-memory-save.sh`.
set -uo pipefail
hook="$(cd "$(dirname "$0")" && pwd)/memory-save.sh"
fails=0
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
check() { # check <name> <command...>
  if "${@:2}"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails+1)); fi
}
run() { # run <cwd> <transcript> [session]
  jq -n --arg c "$1" --arg t "$2" --arg s "${3:-s1}" '{session_id:$s,transcript_path:$t,cwd:$c}' | bash "$hook"
}

repo="$tmp/repo"; git init -q "$repo"
git -C "$repo" -c user.name=t -c user.email=t@t commit -q --allow-empty -m init
store="$tmp/store"; mkdir -p "$store/s1/subagents"
printf '{"n":1}\n' > "$store/s1.jsonl"
printf '{"a":1}\n' > "$store/s1/subagents/agent-x.jsonl"
mkdir -p "$repo/.ai/memory"; work="$repo/.ai/memory/working"

run "$repo" "$store/s1.jsonl"; code=$?
check "exits 0" test $code -eq 0
check "copies the transcript" cmp -s "$store/s1.jsonl" "$work/claude-code/s1.jsonl"
check "copies the subagent transcripts" cmp -s "$store/s1/subagents/agent-x.jsonl" "$work/claude-code/s1/subagents/agent-x.jsonl"
check "working/ ignores itself" test "$(cat "$work/.gitignore")" = '*'
check "git sees nothing new" test -z "$(git -C "$repo" status --porcelain)"

printf '{"n":2}\n' >> "$store/s1.jsonl"
run "$repo" "$store/s1.jsonl"
check "a later turn updates the copy" cmp -s "$store/s1.jsonl" "$work/claude-code/s1.jsonl"

git -C "$repo" worktree add -q -b wt "$repo/.worktrees/wt"
printf '{"w":1}\n' > "$store/s2.jsonl"
run "$repo/.worktrees/wt" "$store/s2.jsonl" s2
check "a worktree saves into the main worktree" test -f "$work/claude-code/s2.jsonl"
check "nothing is saved inside the worktree" test ! -e "$repo/.worktrees/wt/.ai"

bare="$tmp/bare"; git init -q "$bare"
run "$bare" "$store/s1.jsonl"; code=$?
check "a repository without .ai/memory/ exits 0 and writes nothing" test $code -eq 0 -a ! -e "$bare/.ai"

mkdir "$tmp/plain"
run "$tmp/plain" "$store/s1.jsonl"; code=$?
check "outside git it exits 0 and writes nothing" test $code -eq 0 -a ! -e "$tmp/plain/.ai"

run "$repo" "$store/missing.jsonl" s3; code=$?
check "a missing transcript exits 0 and writes nothing" test $code -eq 0 -a ! -e "$work/claude-code/s3.jsonl"

echo 'not json' | bash "$hook"; code=$?
check "bad input exits 0" test $code -eq 0

broken="$tmp/broken"; git init -q "$broken"
mkdir -p "$broken/.ai/memory/working"; touch "$broken/.ai/memory/working/claude-code"
err=$(run "$broken" "$store/s1.jsonl" 2>&1 >/dev/null); code=$?
check "a failed copy still exits 0" test $code -eq 0
check "a failed copy says so on stderr" grep -q 'memory-save: could not copy' <<<"$err"

exit $((fails > 0))
