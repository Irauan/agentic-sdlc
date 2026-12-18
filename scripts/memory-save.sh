#!/usr/bin/env bash
# Stop hook: copy the session's raw transcript, subagents included, to .ai/memory/working/claude-code/ in the main worktree,
# as templates/memory.md describes. Compaction only appends to the transcript, so a copy at the end of every turn keeps it whole.
# It saves only in a project that has .ai/memory/, so transcripts never land in a project that did not opt in.
# It never blocks the turn: any failure exits 0 with a note on stderr.
set -uo pipefail
input=$(cat)
session=$(jq -r '.session_id // empty' <<<"$input" 2>/dev/null)
transcript=$(jq -r '.transcript_path // empty' <<<"$input" 2>/dev/null)
cwd=$(jq -r '.cwd // empty' <<<"$input" 2>/dev/null)
[[ -n $session && -f $transcript && -d $cwd ]] || exit 0
common=$(git -C "$cwd" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || exit 0
memory="$(dirname "$common")/.ai/memory"
[[ -d $memory ]] || exit 0
dest="$memory/working/claude-code"
{
  mkdir -p "$dest"
  [[ -e $dest/../.gitignore ]] || printf '*\n' > "$dest/../.gitignore"
  cp -f "$transcript" "$dest/$session.jsonl.tmp" && mv -f "$dest/$session.jsonl.tmp" "$dest/$session.jsonl"
  side="${transcript%.jsonl}"
  if [[ -d $side ]]; then mkdir -p "$dest/$session" && cp -Rf "$side/." "$dest/$session/"; fi
} || echo "memory-save: could not copy the transcript to $dest" >&2
exit 0
