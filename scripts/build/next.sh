#!/usr/bin/env bash
# Say what a task does next, as JSON in the format of docs/build.md:
#   next.sh <issue> <task or all>
#   next.sh <issue> <task or all> lost <node>    the agent of that node ended without a report
# A node that it names counts as started, so a second call says to wait. It also updates tasks.md and build.md.
# Exits 1 when the record does not allow the next step, and says why.
# next.jq decides; this script learns the facts that it asks for, and does what the answer needs.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 2 || ( $# == 4 && $3 == lost ) ]] || stop "Usage: next.sh <issue> <task or all> [lost <node>]"
issue=$1 task=$2
hold_record "$issue"
record=$(read_record "$issue")

facts=(--arg task "$task" --arg lost "${4:-}" --arg now "$(date -u +%FT%TZ)")
while :; do
  out=$(jq -c -f "$here/next.jq" "${facts[@]}" <<<"$record" | tr -d '\r')
  # Read the need with bash, since a process costs time on each round of the loop.
  need=; re='^\{"need":"([^"]+)"\}$'; [[ $out =~ $re ]] && need=${BASH_REMATCH[1]}
  case $need in
    "") break ;;
    worktree) release_record "$issue"; bash "$here/worktree.sh" "$issue" "$task" >/dev/null; hold_record "$issue"; record=$(read_record "$issue") ;;
    head) value=$(task_head "$record" "$task"); facts+=(--arg head "$value") ;;
    tests_running) if tests_running "$issue" "$task"; then facts+=(--argjson tests_running true); else facts+=(--argjson tests_running false); fi ;;
    pending) value=$(unrecorded "$record" "$task"); facts+=(--arg pending "$value") ;;
    verify) value=$(bash "$here/checklist.sh" "$issue" "$task" verify | jq 'length > 0' | tr -d '\r'); facts+=(--argjson verify "$value") ;;
    verdict) if value=$(bash "$here/verdict.sh" "$issue" "$task"); then facts+=(--argjson verdict null); else facts+=(--arg verdict "$value"); fi ;;
    stopped) if value=$(bash "$here/stop.sh" "$issue" "$task"); then facts+=(--argjson stopped null); else facts+=(--arg stopped "$value"); fi ;;
    into) value=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null || echo the default one); facts+=(--arg into "$value") ;;
    *) stop "next.jq asked for a fact that next.sh does not know: $need" ;;
  esac
done
reason=$(jq -r '.stop // empty' <<<"$out" | tr -d '\r')
[[ -z $reason ]] || stop "$reason"

# Saves the record, writes the documents, and prints the answer.
said=$(jq .said <<<"$out" | tr -d '\r')
save_record "$issue" "$(jq .record <<<"$out")"
release_record "$issue"
for node in $(jq -r '.nodes[].node' <<<"$said" | tr -d '\r'); do
  said=$(jq --arg node "$node" --arg path "$(bash "$here/prompt.sh" "$issue" "$task" "$node")" '(.nodes[] | select(.node == $node)).prompt = "Read \($path) and do what it says."' <<<"$said")
done
bash "$here/tasks.sh" "$issue" >&2
bash "$here/render.sh" "$issue"
# The labels never stop the loop. They are tried again at the next step, and before the pull request opens.
bash "$here/state.sh" "$issue" >&2 || true
printf '%s\n' "$said" | tr -d '\r'
