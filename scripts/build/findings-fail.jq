# The fail that a finding file names: the failed item of the run's checklist, or its failure-N. Input: the record and the file.
.[1] as $file | .[0].runs[] | select(.number == $file.run)
    | [(.checklist[] | select(.result == "fail" and .item == $file.item)), (.failures | to_entries[] | select("failure-\(.key + 1)" == $file.item) | .value)] | first // empty
