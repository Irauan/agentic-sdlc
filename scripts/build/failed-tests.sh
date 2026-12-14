#!/usr/bin/env bash
# Name the failures in the output of a failed test command: failed-tests.sh <command> < output.
# Prints one per line, without what changes each time, such as the time a test took. A command that fails without naming a test is
# one failure, named by the command.
failed=$(LC_ALL=C sed -E 's/\r$//; s/\x1b\[[0-9;]*[A-Za-z]//g; s/[[:space:]]*[([]?[0-9.]+ ?(ms|s)[])]?[[:space:]]*$//; s/^([[:space:]]*not ok) [0-9]+/\1/; s/^[[:space:]]+//' \
  | LC_ALL=C grep -E '(^|[^[:alnum:]])(not ok|FAIL|FAILED|Failed|failed)([^[:alnum:]]|$)|✗|✕|✘|×|●' \
  | LC_ALL=C grep -vE '[0-9]+ ((tests?|specs?|examples?|suites?|checks?) )?(failed|failures?|failing)|(failed|failures?|Failed|Failures)[:=,]? *[0-9]+' \
  | awk '!seen[$0]++')
printf '%s\n' "${failed:-$1}"
