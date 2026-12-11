#!/usr/bin/env bash
# End a run: end.sh <issue> <"pull request", returned, or stopped> [link of the pull request]. The hooks then leave the session alone.
# The folder stays, and the next run of the issue keeps the data of this one next to its own.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
issue=${1:-} how=${2:-} link=${3:-}
[[ $how == returned || $how == stopped ]] && [[ -z $link ]] || [[ $how == "pull request" && -n $link ]] || stop "Usage: end.sh <issue> <\"pull request\", returned, or stopped> [link of the pull request]"
hold_record "$issue"
record=$(read_record "$issue")
jq -e '.ended == null' >/dev/null <<<"$record" || stop "The run of issue $issue already ended."
[[ $how != "pull request" ]] || jq -e '.work.all.state == "passed"' >/dev/null <<<"$record" || stop "The whole issue did not pass, so the run cannot end with a pull request."
save_record "$issue" "$(jq --arg how "$how" --arg link "$link" --arg now "$(date -u +%FT%TZ)" '
  .ended = {at: $now, how: $how, finished: (.work.all.state == "passed")} | if $link != "" then .pull_request = $link else . end' <<<"$record")"
release_record "$issue"
bash "$here/tasks.sh" "$issue" >&2
bash "$here/render.sh" "$issue"
