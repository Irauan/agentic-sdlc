# Functions that read and save the data of a run, described in docs/build.md. Source this file.

# The folder of the issue's run, in the main checkout even when called from a worktree.
record_dir() { # record_dir <issue>
  local common
  common=$(git rev-parse --path-format=absolute --git-common-dir) || return
  echo "$(dirname "$common")/.worktrees/build-$1"
}

read_record() { # read_record <issue>: prints build.json
  local dir
  dir=$(record_dir "$1") || return
  [[ -f $dir/build.json ]] || { echo "Issue $1 has no run on this machine." >&2; return 1; }
  tr -d '\r' < "$dir/build.json"
}

# Replaces build.json in one step, so an interruption leaves the old one or the new one, never half a file.
save_record() { # save_record <issue> <json>
  local dir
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

# SHA-256 of a text, the same with Windows and Unix line endings.
text_hash() { tr -d '\r' | sha256sum | cut -d' ' -f1; }

# The manual checks in the message of a commit, one per line.
commit_checks() { git show -s --format=%B "$1" | tr -d '\r' | sed -n 's/^Check:[[:space:]]*//p'; }
