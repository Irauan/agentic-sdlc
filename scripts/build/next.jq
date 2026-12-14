# What a task does next, decided from the record alone. Input: the record. Arguments: task, lost (the node whose agent ended
# without a report, or ""), now, and the facts below, which next.sh learns from the repository only when this program asks.
#   head: the branch's last commit   tests_running: true or false   pending: what unrecorded says   verify: whether verify has items
#   verdict: null on PASS, else what verdict.sh said   stopped: null when stop.sh lets the loop go on, else what it said
#   into: the default branch, for a conflict of the whole issue
# Output, as next.sh would end: {need: <fact>}, {stop: <message>}, or {record, said}, where said is the answer.
def need($fact): if $ARGS.named | has($fact) then $ARGS.named[$fact] else error({need: $fact}) end;
def stop($message): error({stop: $message});
def task_value: $task | tonumber? // $task;
def answer($do; more): error({record: ., said: ({task: task_value, do: $do, round: .work[$task].round, nodes: [], reason: null, question: null} | more)});
def ask($kind; $reason; $evidence; $recommendation):
  .work[$task].state = "asking" | .questions += [{number: (([.questions[].number] | max // 0) + 1), task: task_value, kind: $kind,
    reason: $reason, evidence: $evidence, recommendation: $recommendation, at: $now, answer: null}]
  | .questions[-1].number as $question | answer("ask"; .question = $question | .reason = $reason);
def answer_start($reason; $names):
  [.work[$task].active[] | select(.node | IN($names[])) | {node, agent, findings}] as $nodes
  | answer("start"; .nodes = $nodes | .reason = (if $reason == "" then null else $reason end));
def start($reason; $nodes): # $nodes: [{node, findings}]
  need("head") as $head | .issue as $issue | .work[$task] |= (.round as $round | .state = "running"
    | .active += [$nodes[] | {node, round: $round, agent: "Issue \($issue), task \($task), \(.node), round \($round)", findings, from: $head, started_at: $now, tokens: null, lost: 0, reason: (if $reason == "" then null else $reason end)}])
  | answer_start($reason; $nodes | map(.node));

# The runs of this round that count: a check only on the branch's last commit, and after the last change.
def counted: .work[$task].round as $round | [.runs[] | select((.task | tostring) == $task and .round == $round and .result != "decision")];
def did($node): [counted[] | select(.node == $node)] | last;
def checked($node): counted as $runs | ([$runs[] | select(.node | IN("test", "build")) | .number] | max // 0) as $changed
  | [$runs[] | select(.node == $node and .number > $changed and .commit == need("head"))] | last;
def open: [.findings[] | select(.status == "" and (.found.task | tostring) == $task)];
def found_by($all): .found.run as $by | first($all.runs[] | select(.number == $by) | .node);
# A test goes first for a problem of the tests, and for wrong behavior that verification or review found, since no test covers it.
def for_test: . as $all | [open[] | .number as $n | select(.sent_to == "test" or ((found_by($all) == "verify" or (found_by($all) == "review" and (.breaks | test("^(requirement|scenario)-")))) and (any($all.runs[]; .node == "test" and any(.received[]; . == $n)) | not))) | .number];
def for_build: [open[] | select(.sent_to == "build") | .number];

def next_round($step): .work[$task] |= (.round += 1 | .step = $step);
# The round did not pass: back to test or build, unless the loop is not working.
def end_round($why):
  if open == [] then stop("Nothing is left to fix, and the work does not pass:\n\($why)") else . end
  | need("stopped") as $stopped
  | if $stopped == null then . else
      ($stopped | split("\n")) as $lines | ($lines | index("")) as $blank
      | ask("stopped"; $lines[:$blank] | join(" "); if $blank == null then "" else $lines[$blank + 1:] | join("\n") end;
          "Read the open findings. Let the loop go on if they can still be fixed, return the issue if its plan or its specification is wrong, or end the run.")
    end
  | if for_test != [] then next_round("test") else next_round("build") end;

def steps($whole; $conflict):
  (.work[$task].step // "") as $step
  | if $step == "" then .work[$task] |= (.round = 1 | .step = (if $whole then "run-tests" else "test" end)) | steps($whole; $conflict)
    elif $step == "conflict" then
      # A conflict that comes back each time never reaches stop.sh, which looks at findings.
      (if .work[$task] | .round - .counted_from + 1 >= 10 then
        ask("stopped"; "Ten rounds ended and the task still conflicts with the feature branch."; "The branch of the task is at \(need("head")).";
          "Look at what the two change. Let the loop go on, return the issue if its tasks should not touch the same files, or end the run.")
      else . end)
      | (if $task == "all" then need("into") else .branch end) as $into
      | next_round("build")
      | steps($whole; "The branch \($into) has changes that conflict with this work. Merge it into the branch of the worktree and solve the conflict, keeping what both do.")
    elif $step == "test" then
      (if did("test") == null then start(""; [{node: "test", findings: for_test}]) else . end)
      | .work[$task].step = "build" | steps($whole; $conflict)
    elif $step == "build" then
      (if did("build") == null then
        # A round that only corrected tests has nothing to build.
        .work[$task].round as $round | any(.runs[]; (.task | tostring) == $task and .round == $round and .node == "build") as $again
        | if $conflict != "" or $again or $round == 1 or for_build != [] then start($conflict; [{node: "build", findings: for_build}]) else . end
      else . end)
      | .work[$task].step = "run-tests" | steps($whole; $conflict)
    elif $step == "run-tests" then
      (checked("run-tests").result // "") as $result
      | if $result == "" then .work[$task].state = "running" | answer("run-tests"; .)
        elif $result == "pass" then .work[$task].step = "check" | steps($whole; $conflict)
        else end_round("The tests failed.") | steps($whole; $conflict) end
    elif $step == "check" then
      # A commit after the tests ran sends the work through them again.
      if (checked("run-tests").result // "") != "pass" then .work[$task].step = "run-tests" | steps($whole; $conflict) else
        need("verify") as $verify | . as $all | open as $open
        | [(select($verify and checked("verify") == null) | {node: "verify", findings: [$open[] | select(found_by($all) == "verify") | .number]}),
           (select(checked("review") == null) | {node: "review", findings: [$open[] | select(found_by($all) != "verify") | .number]})] as $nodes
        | if $nodes != [] then start(""; $nodes) else . end
        | need("verdict") as $verdict
        | if $verdict == null then need("head") as $head | .work[$task] |= (.state = "passed" | .step = "join" | .passed = $head) | answer("passed"; .)
          else end_round($verdict | split("\n")[1:] | join("\n")) | steps($whole; $conflict) end
      end
    else stop("Task \($task) is in the step \"\($step)\", which has no next one.") end;

def main:
  if .ended != null then stop("The run of issue \(.issue) ended.") else . end
  | if .work[$task] == null then stop("The run has no task \"\($task)\".\(if (.tasks | length) == 1 then " An issue with one task uses only \"all\"." else "" end)") else . end
  | ($task == "all" and (.tasks | length) > 1) as $whole
  | if $whole then
      ([.work | to_entries[] | select(.key != "all" and .value.state != "joined") | .key] | join(", ")) as $waiting
      | if $waiting != "" then stop("These tasks have not joined the feature branch: \($waiting).") else . end
    else . end
  | if .work[$task].worktree == null then need("worktree") else . end
  | need("head") as $head
  | if $lost != "" then
      if any(.work[$task].active[]; .node == $lost) | not then stop("The node \($lost) of task \($task) is not running.") else . end
      | (.work[$task].active[] | select(.node == $lost)) |= (.lost += 1)
      | if first(.work[$task].active[] | select(.node == $lost) | .lost) >= 3 then
          .work[$task].active |= map(select(.node != $lost))
          | ask("lost"; "The agent of \($lost) ended without a report three times."; "Three agents in a row were started for round \(.work[$task].round) and left no report.";
              "Look at what the last agent did, and let the loop try again if nothing is wrong with the task.")
        else . end
      # It may have left work behind, and it still needs what the one before was told.
      | answer_start([.work[$task].active[] | select(.node == $lost) | [.reason, "The agent before ended without a report."] | map(strings) | join(" ")] | join("\n"); [$lost])
    else . end
  | .work[$task].state as $state
  | if $state | IN("passed", "joined") then answer("passed"; .)
    elif $state == "asking" then
      ([.questions[] | select((.task | tostring) == $task and .answer == null) | .number] | first) as $question
      | if $question != null then first(.questions[] | select(.number == $question) | .reason) as $reason | answer("ask"; .question = $question | .reason = $reason)
        else .work[$task].state = "running" end
    else . end
  | if .work[$task].active != [] then answer("wait"; .) else . end
  | if need("tests_running") then answer("wait"; .) else . end
  | if need("pending") != "" then stop(need("pending")) else . end
  | steps($whole; "");

try main catch (if type == "object" then . else error end)
