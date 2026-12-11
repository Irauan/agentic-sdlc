#!/usr/bin/env bash
# Open the pull request of an issue that passed, and end its run: pull-request.sh <issue> <title> <file with the summary>.
# It adds to the summary the corrected tests, the departures, and the links. Exits 1 without opening it when the issue did not pass
# or when the branch conflicts with the default one, which sends the work back to build. Safe to run again after a failure.
set -euo pipefail
here=$(dirname "${BASH_SOURCE[0]}")
source "$here/record.sh"
[[ $# == 3 && -n $2 && -s $3 ]] || stop "Usage: pull-request.sh <issue> <title> <file with the summary>"
issue=$1 title=$2
verdict=$(bash "$here/verdict.sh" "$issue" all) || stop "The whole issue did not pass: $verdict"
hold_record "$issue"
record=$(read_record "$issue")
[[ $(jq '.ended == null and .work.all.state == "passed"' <<<"$record" | tr -d '\r') == true ]] || stop "The run ended, or next.sh did not give the PASS yet."
branch=$(jq -r .branch <<<"$record" | tr -d '\r')

git fetch -q origin || stop "The remote could not be reached."
main=$(git symbolic-ref --short refs/remotes/origin/HEAD) && main=${main#origin/}
if ! conflict=$(git merge-tree --write-tree --name-only "origin/$main" "$branch" 2>&1); then
  save_record "$issue" "$(jq '.work.all |= (.state = "running" | .step = "conflict" | .passed = null)' <<<"$record")"
  stop "The branch conflicts with $main in: $(sed '1d; /^$/,$d' <<<"$conflict" | paste -sd ' '). Go on with: bash \"$here/next.sh\" $issue all"
fi
release_record "$issue"
git push -q origin "refs/heads/$branch"
bash "$here/state.sh" "$issue"

body=$(mktemp); trap 'rm -f "$body"' EXIT
{
  cat "$3"
  jq -r '
    def section($title; rows): "", "## \($title)", "", ([rows] | if . == [] then "None." else .[] end);
    section("Corrected tests"; .locks[] | .reason as $reason | .supported_by as $by | .corrections[] | "- `\(.what)`: expected \(.old), and now \(.new). \($reason) (\($by))"),
    section("Departures from the design"; .runs[].departures[] | "- \(.what | sub("\\.?\\s*$"; ".")) Why: \(.why)"),
    "", "Closes #\(.issue). The full record of the build is in `build.md`, attached to the issue."' <<<"$record" | tr -d '\r'
} > "$body"
url=$(gh pr list --head "$branch" --state open --json url --jq '.[0].url // empty' | tr -d '\r')
if [[ -n $url ]]; then gh pr edit "$url" --title "$title" --body-file "$body" >/dev/null; else url=$(gh pr create --head "$branch" --base "$main" --title "$title" --body-file "$body" | tail -1 | tr -d '\r'); fi
bash "$here/end.sh" "$issue" "pull request" "$url"
echo "$url"
bash "$here/send.sh" "$issue"
