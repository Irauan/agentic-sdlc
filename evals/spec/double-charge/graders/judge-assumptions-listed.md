---
type: llm
focus: last_message
---
You see Claude's final reply to this request: "Bug report: when a customer double-clicks Pay at checkout, their card is charged twice. Write the spec for the fix." The reply should show the spec Claude wrote (a Goal and numbered acceptance criteria), then its assumptions. Judge only the rule below; ignore everything else.

PASS if, after the spec, the reply lists the choices Claude made on its own as assumptions, and every choice the acceptance criteria fix that the bug report did not give (such as how close together clicks must be to count as a repeat, whether Pay can be retried after a decline, or that a separate new order is still charged) appears among them. The single charge and single outcome for repeated Pay come from the bug report itself and need not be listed. FAIL if there is no list of assumptions after the spec, or if such a choice appears only in the criteria.
