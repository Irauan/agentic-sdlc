# Functions that read and save the data of a run, described in docs/build.md. Source this file.

# The main checkout, even from a worktree, in $record_root. Asks Git once per folder, so a script that calls it first, before its
# subshells, asks once in all.
find_root() {
  [[ ${record_root_of:-} != "$PWD" ]] || return 0
  record_root=$(git rev-parse --path-format=absolute --git-common-dir) || return
  record_root=${record_root%/*} record_root_of=$PWD
}

# The folder of the issue's run, in the main checkout even when called from a worktree.
record_dir() { find_root && echo "$record_root/.worktrees/build-$1"; } # record_dir <issue>

# The issue whose run belongs to a session and is in progress. Prints nothing when there is none, or outside a repository.
session_run() { # session_run <session>
  local common file issue
  common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || return 0
  for file in "$(dirname "$common")"/.worktrees/build-*/build.json; do
    [[ -n $1 && -f $file ]] || continue
    issue=$(jq -r --arg session "$1" 'select(.session == $session and .ended == null) | .issue' "$file" | tr -d '\r')
    [[ -z $issue ]] || { echo "$issue"; return; }
  done
}

read_record() { # read_record <issue>: prints build.json
  local dir
  dir=$(record_dir "$1") || return
  [[ -f $dir/build.json ]] || { echo "Issue $1 has no run on this machine." >&2; return 1; }
  tr -d '\r' < "$dir/build.json"
}

# Keeps other scripts from changing the record until this one exits. A script that saves calls it before it reads, so that two
# that overlap, such as the tests of one task and the report of another, do not drop what the other wrote.
hold_record() { # hold_record <issue>
  local lock pid tries=0
  find_root || return
  lock=$(record_dir "$1")/changing
  [[ -d ${lock%/*} ]] || { echo "Issue $1 has no run on this machine." >&2; return 1; }
  until mkdir "$lock" 2>/dev/null; do
    # The script that held it was killed before it could let go.
    # It is only dead when the lock still has its number after that, since a holder can let go, and another take it, at any moment.
    pid=$(cat "$lock/pid" 2>/dev/null) || pid=
    if [[ -n $pid ]] && ! kill -0 "$pid" 2>/dev/null && mkdir "$lock.stale" 2>/dev/null; then
      [[ $(cat "$lock/pid" 2>/dev/null) != "$pid" ]] || rm -rf "$lock"
      rmdir "$lock.stale"; continue
    fi
    (( ++tries < 300 )) || { echo "Another script has been changing the record for too long. If none is running, delete $lock and $lock.stale." >&2; return 1; }
    sleep 0.1
  done
  echo $$ > "$lock/pid"
  trap 'rm -rf "'"$lock"'"' EXIT
}
release_record() { rm -rf "$(record_dir "$1")/changing"; trap - EXIT; } # release_record <issue>: before calling a script that holds it

# For jq, given a run: its fails without a finding that are the same problem as the one in an item.
same_fails='def same_fails($item): [.checklist[] | select(.result == "fail" and .finding == null)] as $fails | first($fails[] | select(.item == $item)) as $fail
  | [$fails[] | select(.item == $item or (.place == $fail.place and (.breaks == $fail.breaks or .problem == $fail.problem)))];'

# What the reports of a task say and the session did not record yet, one per line. With no task, of all of them.
unrecorded() { # unrecorded <json> [task or all]
  jq -r --arg task "${2:-}" '. as $run | .runs[]? | select($task == "" or (.task | tostring) == $task) | . as $r
    | (.checklist[]? | select(.result == "fail" and .finding == null and $r.node != "run-tests") | "Run \($r.number): the fail in \(.item) has no finding."),
      (.failures[]? | select(.before != true and .finding == null) | "Run \($r.number): the failure of \(.test) has no finding."),
      (.closed[]? | .finding as $n | select(any($run.findings[]?; .number == $n and any(.closings[]?; . == $r.number)) | not) | "Run \($r.number): finding \($n) was not closed, and the report says that it is \(.status)."),
      (select(.has_lock and (any($run.locks[]?; .task == $r.task and .commit == $r.commit) | not)) | "Run \($r.number): its tests were not locked.")' <<<"$1" | tr -d '\r'
}

# Replaces build.json in one step, so an interruption leaves the old one or the new one, never half a file.
save_record() { # save_record <issue> <json>
  local dir
  find_root || return
  dir=$(record_dir "$1") || return
  jq -e --arg now "$(date -u +%FT%TZ)" 'if type == "object" and has("issue") then .updated_at = $now else empty end' <<<"$2" > "$dir/build.json.new" \
    || { rm -f "$dir/build.json.new"; echo "The record of issue $1 was not saved: the data is not a run." >&2; return 1; }
  mv -f "$dir/build.json.new" "$dir/build.json"
}

stop() { echo "$1" >&2; exit 1; }

# The commit at the end of a task's branch, read from any worktree.
task_head() { # task_head <json> <task or all>
  local branch
  branch=$(jq -r --arg task "$2" '.work[$task].branch // empty' <<<"$1" | tr -d '\r')
  [[ -n $branch ]] || { echo "The run has no task \"$2\"." >&2; return 1; }
  git rev-parse -q --verify "refs/heads/$branch" || { echo "The branch $branch does not exist." >&2; return 1; }
}

# Whether the tests of a task are running now. They can take long, so the session runs them in the background.
tests_running() { # tests_running <issue> <task or all>
  local file; file=$(record_dir "$1")/tests-$2.pid
  [[ -s $file ]] && kill -0 "$(cat "$file")" 2>/dev/null
}

# SHA-256 of a text, the same with Windows and Unix line endings.
text_hash() { tr -d '\r' | sha256sum | cut -d' ' -f1; }

# The manual checks in the message of a commit, one per line.
commit_checks() { git show -s --format=%B "$1" | tr -d '\r' | sed -n 's/^Check:[[:space:]]*//p'; }
