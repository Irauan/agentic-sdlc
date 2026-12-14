# What undoes a build's change to the locked tests of a task. Input: the record. Argument: task (or "all").
# Prints one line per locked file, with its last lock: path, commit, and its hash, or "deleted" when the lock has no such file.
[.locks[] | select($task == "all" or (.task | tostring) == $task) | .commit as $commit | .files[] + {commit: $commit}]
| reduce .[] as $file ({}; .[$file.path] = $file) | .[] | [.path, .commit, .hash // "deleted"] | @tsv
