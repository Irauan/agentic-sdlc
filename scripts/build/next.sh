#!/usr/bin/env bash
# Say what a task does next, as JSON in the format of docs/build.md:
#   next.sh <issue> <task or all>
#   next.sh <issue> <task or all> lost <node>    the agent of that node ended without a report
# A node that it names counts as started, so a second call says to wait. It also updates tasks.md and build.md.
# Exits 1 when the record does not allow the next step, and says why.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 2 || ( $# == 4 && $3 == lost ) ]] || stop "Usage: next.sh <issue> <task or all> [lost <node>]"
issue=$1 task=$2
hold_record "$issue"
record=$(read_record "$issue")
get() { jq -r --arg task "$task" ".work[\$task] as \$work | $1" <<<"$record" | tr -d '\r'; }
set_to() { record=$(jq --arg task "$task" "$@" <<<"$record"); } # set_to <jq arguments>: changes the record in memory

# Saves the record, writes the documents, and prints the answer.
answer() { # answer <do> [jq arguments with more fields]
  local said; said=$(jq -n --arg do "$1" --arg task "$task" --argjson round "$(get '$work.round')" \
    '{task: ($task | tonumber? // $task), do: $do, round: $round, nodes: [], reason: null, question: null}')
  if [[ $# -gt 1 ]]; then said=$(jq "${@:2}" <<<"$said"); fi
  save_record "$issue" "$record"
  release_record "$issue"
  local node
  for node in $(jq -r '.nodes[].node' <<<"$said" | tr -d '\r'); do
    said=$(jq --arg node "$node" --arg path "$(bash "$here/prompt.sh" "$issue" "$task" "$node")" '(.nodes[] | select(.node == $node)).prompt = "Read \($path) and do what it says."' <<<"$said")
  done
  bash "$here/tasks.sh" "$issue" >&2
  bash "$here/render.sh" "$issue"
  # The labels never stop the loop. They are tried again at the next step, and before the pull request opens.
  bash "$here/state.sh" "$issue" >&2 || true
  printf '%s\n' "$said" | tr -d '\r'
  exit 0
}
ask() { # ask <kind> <reason> <evidence> <recommendation>
  set_to --arg kind "$1" --arg reason "$2" --arg evidence "$3" --arg recommendation "$4" --arg now "$(date -u +%FT%TZ)" '
    .work[$task].state = "asking" | .questions += [{number: (([.questions[].number] | max // 0) + 1), task: ($task | tonumber? // $task), kind: $kind,
      reason: $reason, evidence: $evidence, recommendation: $recommendation, at: $now, answer: null}]'
  answer ask --argjson question "$(get '.questions[-1].number')" --arg reason "$2" '.question = $question | .reason = $reason'
}
start() { # start <reason or empty> <node and its findings, as [{node, findings}]>
  set_to --argjson nodes "$2" --arg reason "$1" --arg head "$head" --arg now "$(date -u +%FT%TZ)" '
    .issue as $issue | .work[$task] |= (.round as $round | .state = "running"
      | .active += [$nodes[] | {node, round: $round, agent: "Issue \($issue), task \($task), \(.node), round \($round)", findings, from: $head, started_at: $now, tokens: null, lost: 0, reason: (if $reason == "" then null else $reason end)}])'
  answer_start "$1" "$(jq -c 'map(.node)' <<<"$2")"
}
answer_start() { # answer_start <reason or empty> <names of the nodes>
  local nodes; nodes=$(jq --arg task "$task" --argjson names "$2" '[.work[$task].active[] | select(.node | IN($names[])) | {node, agent, findings}]' <<<"$record")
  answer start --argjson nodes "$nodes" --arg reason "$1" '.nodes = $nodes | .reason = (if $reason == "" then null else $reason end)'
}

[[ $(get '.ended != null') == false ]] || stop "The run of issue $issue ended."
[[ $(get '$work != null') == true ]] || stop "The run has no task \"$task\".$([[ $(get '.tasks | length') != 1 ]] || echo ' An issue with one task uses only "all".')"
whole=$(get '$task == "all" and (.tasks | length) > 1')
if [[ $whole == true ]]; then
  waiting=$(get '[.work | to_entries[] | select(.key != "all" and .value.state != "joined") | .key] | join(", ")')
  [[ -z $waiting ]] || stop "These tasks have not joined the feature branch: $waiting."
fi
if [[ $(get '$work.worktree') == null ]]; then
  release_record "$issue"; bash "$here/worktree.sh" "$issue" "$task" >/dev/null; hold_record "$issue"
  record=$(read_record "$issue")
fi
head=$(task_head "$record" "$task")

if [[ $# == 4 ]]; then
  node=$4
  [[ $(get "any(\$work.active[]; .node == \"$node\")") == true ]] || stop "The node $node of task $task is not running."
  set_to --arg node "$node" '(.work[$task].active[] | select(.node == $node)) |= (.lost += 1)'
  if [[ $(get "\$work.active[] | select(.node == \"$node\") | .lost") -ge 3 ]]; then
    set_to --arg node "$node" '.work[$task].active |= map(select(.node != $node))'
    ask lost "The agent of $node ended without a report three times." "Three agents in a row were started for round $(get '$work.round') and left no report." \
      "Look at what the last agent did, and let the loop try again if nothing is wrong with the task."
  fi
  # It may have left work behind, and it still needs what the one before was told.
  answer_start "$(get "\$work.active[] | select(.node == \"$node\") | [.reason, \"The agent before ended without a report.\"] | map(strings) | join(\" \")")" "[\"$node\"]"
fi

case $(get '$work.state') in
  passed | joined) answer passed ;;
  asking)
    question=$(get '[.questions[] | select((.task | tostring) == $task and .answer == null) | .number] | first // empty')
    [[ -z $question ]] || answer ask --argjson question "$question" --arg reason "$(get "first(.questions[] | select(.number == $question) | .reason)")" '.question = $question | .reason = $reason'
    set_to '.work[$task].state = "running"' ;;
esac
[[ $(get '$work.active | length') == 0 ]] || answer wait
! tests_running "$issue" "$task" || answer wait
pending=$(unrecorded "$record" "$task")
[[ -z $pending ]] || stop "$pending"

# The runs of this round that count: a check only on the branch's last commit, and after the last change.
runs='[.runs[] | select((.task | tostring) == $task and .round == $work.round and .result != "decision")] as $runs
  | ([$runs[] | select(.node | IN("test", "build")) | .number] | max // 0) as $changed
  | def did($node): [$runs[] | select(.node == $node)] | last;
    def checked($node): [$runs[] | select(.node == $node and .number > $changed and .commit == "'"$head"'")] | last;'
open='[.findings[] | select(.status == "" and (.found.task | tostring) == $task)] as $open
  | def found_by: .found.run as $by | first($all.runs[] | select(.number == $by) | .node);
    # A test goes first for a problem of the tests, and for wrong behavior that verification or review found, since no test covers it.
    def for_test: [$open[] | .number as $n | select(.sent_to == "test" or ((found_by == "verify" or (found_by == "review" and (.breaks | test("^(requirement|scenario)-")))) and (any($all.runs[]; .node == "test" and any(.received[]; . == $n)) | not))) | .number];
    def for_build: [$open[] | select(.sent_to == "build") | .number];'
open=". as \$all | $open"

next_round() { # next_round <step>
  set_to --arg step "$1" '.work[$task] |= (.round += 1 | .step = $step)'
}
# The round did not pass: back to test or build, unless the loop is not working.
end_round() {
  local reasons
  if [[ $(get "$open \$open | length") == 0 ]]; then stop "Nothing is left to fix, and the work does not pass:"$'\n'"$1"; fi
  if ! reasons=$(bash "$here/stop.sh" "$issue" "$task"); then
    ask stopped "$(sed '/^$/,$d' <<<"$reasons" | paste -sd ' ')" "$(sed '1,/^$/d' <<<"$reasons")" \
      "Read the open findings. Let the loop go on if they can still be fixed, return the issue if its design or its specification is wrong, or end the run."
  fi
  if [[ $(get "$open for_test | length") != 0 ]]; then next_round test; else next_round build; fi
}

conflict=
while true; do
  case $(get '$work.step // ""') in
    "") set_to --arg step "$([[ $whole == true ]] && echo run-tests || echo test)" '.work[$task] |= (.round = 1 | .step = $step)' ;;
    conflict)
      # A conflict that comes back each time never reaches stop.sh, which looks at findings.
      if [[ $(get '$work.round - $work.counted_from + 1 >= 10') == true ]]; then
        ask stopped "Ten rounds ended and the task still conflicts with the feature branch." "The branch of the task is at $head." \
          "Look at what the two change. Let the loop go on, return the issue if its tasks should not touch the same files, or end the run."
      fi
      into=$(get .branch)
      if [[ $task == all ]]; then into=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null || echo the default one); fi
      conflict="The branch $into has changes that conflict with this work. Merge it into the branch of the worktree and solve the conflict, keeping what both do."
      next_round build ;;
    test)
      [[ $(get "$runs did(\"test\") != null") == true ]] || start "" "$(get "$open [{node: \"test\", findings: for_test}] | tojson")"
      set_to '.work[$task].step = "build"' ;;
    build)
      if [[ $(get "$runs did(\"build\") != null") == false ]]; then
        # A round that only corrected tests has nothing to build.
        again=$(get 'any(.runs[]; (.task | tostring) == $task and .round == $work.round and .node == "build")')
        if [[ -n $conflict || $again == true || $(get '$work.round') == 1 || $(get "$open for_build | length") != 0 ]]; then
          start "$conflict" "$(get "$open [{node: \"build\", findings: for_build}] | tojson")"
        fi
      fi
      set_to '.work[$task].step = "run-tests"' ;;
    run-tests)
      case $(get "$runs checked(\"run-tests\").result // \"\"") in
        "") set_to '.work[$task].state = "running"'; answer run-tests ;;
        pass) set_to '.work[$task].step = "check"' ;;
        *) end_round "The tests failed." ;;
      esac ;;
    check)
      # A commit after the tests ran sends the work through them again.
      if [[ $(get "$runs checked(\"run-tests\").result // \"\"") != pass ]]; then set_to '.work[$task].step = "run-tests"'; continue; fi
      verify=$(bash "$here/checklist.sh" "$issue" "$task" verify | jq 'length > 0' | tr -d '\r')
      nodes=$(get "$runs $open
        [(select($verify and checked(\"verify\") == null) | {node: \"verify\", findings: [\$open[] | select(found_by == \"verify\") | .number]}),
         (select(checked(\"review\") == null) | {node: \"review\", findings: [\$open[] | select(found_by != \"verify\") | .number]})] | tojson")
      [[ $nodes == '[]' ]] || start "" "$nodes"
      if verdict=$(bash "$here/verdict.sh" "$issue" "$task"); then
        set_to --arg head "$head" '.work[$task] |= (.state = "passed" | .step = "join" | .passed = $head)'
        answer passed
      fi
      end_round "$(sed 1d <<<"$verdict")" ;;
    *) stop "Task $task is in the step \"$(get '$work.step')\", which has no next one." ;;
  esac
done
