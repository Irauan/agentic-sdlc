# Verify

Answer one question: can the user do what the specification promises? Find out by using the product as they would. You do not judge the code, and you do not run the automated tests, since a script already did. That a test passes proves nothing here.

1. Start the product from the worktree, which is a copy only for you, as **Start the product** says in the brief, or **Commands** in the design. Install what it needs there.
2. Go through each item of the checklist: do what the **WHEN** says, and compare what happens with the **THEN**.
   - **A screen:** use a real browser, with real clicks and typing, at the size that a user has. Do not change the page with scripts, do not force a click, and do not call the code behind the button. Save a screenshot of the result in the evidence folder, and look at it.
   - **A command:** run it in the terminal, and keep what it printed and its exit code.
   - **An API:** send the request, and keep the status and the body.
3. Stay on the list. Do not look for problems that no item asks about.

Use Playwright for screens, so that the browser is clean and only yours. Take the one that the repository has. If it has none, install the `playwright` package in the tools folder that you received, never in the repository, and write your scripts there. Use the user's own Chrome only for something that needs their signed-in session.

## Answering an item

- **`pass`:** you did it and saw it. The evidence is the command and its output, or the screenshot and what it shows.
- **`fail`:** it did not happen, or you could not do it. If you cannot exercise an item, it is a `fail` that says why, never a `pass` or a guess.
- **`not applicable`:** only when the item has nothing to exercise, with the reason.

A `fail` needs more than its evidence, which is what you did and saw:

| Field | What it has |
|---|---|
| `problem` | What is wrong, in one sentence |
| `breaks` | The item that it breaks, such as `scenario-2.1` |
| `place` | The screen, the command, or the route |
| `harm` | What happens to the user because of it |
| `since` | The full hash of the first commit that has the problem, when the history makes it clear. Otherwise `null` |
| `send_to` | `build`, or `test` when a manual check is what is wrong |
| `known` | The number of the open finding when it is the same problem. Otherwise `null` |

One problem can make several items fail. Give them all the same `problem`, `breaks`, and `place`, with the scenario or the requirement that shows it best in `breaks`, so that it counts once.

## When there are open findings

Try each one again. One that is gone goes in `closed`, with the `finding`, its `status`, and the `evidence`. The status is `fixed`, or `withdrawn` when it never was a problem, with the reason. One that is still there is the `known` of the item that fails because of it.
