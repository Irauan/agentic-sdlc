# What changed in the locked tests, one line per change. Input: the facts check-lock.sh gathers, one line each, split by tabs:
#   lock <commit> <on the branch: yes or no> <recorded checks hash> <checks hash of the commit> <recorded checks, base64> <checks of the commit, base64>
#   file <path> <recorded hash> <commit> <hash at the commit> <hash at the branch's last commit> <hash in the worktree, empty without one>
# A hash is "deleted" where there is no file. Run it with -rnR.
  inputs | split("\t")
  | if .[0] == "lock" then .[1:] as [$commit, $on_branch, $hash, $real_hash, $checks, $real]
      | if $on_branch != "yes" then "The commit \($commit), which locked the tests, is not on the branch any more."
        # As the shell compares them: without the newlines at the end.
        elif $real_hash != $hash or ($checks | @base64d | sub("\n+\\z"; "")) != ($real | @base64d | sub("\n+\\z"; "")) then "The manual checks in the record are not the ones of commit \($commit)."
        else empty end
    else .[1:] as [$path, $hash, $commit, $locked, $head, $worktree]
      | (select($locked != $hash) | "\($path): the hash in the record is not the one of commit \($commit)."),
        ((if $head == $locked and $worktree != "" then $worktree else $head end) as $now
          | if $now == $locked then empty
            elif $now == "deleted" then "\($path): the locked test was deleted or renamed."
            else "\($path): the locked test changed." end)
    end
