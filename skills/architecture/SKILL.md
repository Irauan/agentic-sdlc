---
name: architecture
description: Define or revise a repository's architecture with the user, starting from what the product is for and who uses it, deciding the stack, structure, and other items the project needs in rounds of best-practice proposals, and recording them as ARCHITECTURE.md, detail files, and ADRs in a pull request. Show the files and wait for approval before writing.
disable-model-invocation: true
---

# Architecture

Follow [docs/partnership.md](../../docs/partnership.md) for how you work with the user, and write every file and message about the project in English, as [docs/language.md](../../docs/language.md) requires. What the files say, where they live, and how the architecture is found are in [docs/architecture-format.md](../../docs/architecture-format.md). This skill belongs to no lane and touches no issue or label.

## Input

Run with no arguments to define the repository's architecture, or with a request such as "document what exists" to record the architecture of the code it already has. Find the recorded architecture as [Finding the architecture](../../docs/architecture-format.md#finding-the-architecture) says, by the link in `AGENTS.md`, or `CLAUDE.md` when there is no `AGENTS.md`. When it exists, go to **Revise**. Otherwise, start at **Learn the project**.

## Learn the project

Start from the business, not from the code. Business documents say what the product is for, who uses it, and what they need, such as the opening of the `README.md` or a product brief. Find them by their names, by listing the files without opening them, and read only those. Documents about how the code is built, such as internals, setup, contributing, or API references, are technical: do not open them, and do not open the code, unless the user asks, such as with "document what exists". When a document mixes both, read only its business part.

**When the user asks you to read the code**, such as with "document what exists", also read it: the manifests, the folders, and the source files that show how the project is built. Then the summary also says what the code shows: the stack, with the frameworks and the database the manifests name, the folders and what each holds, and the patterns the files follow. Ask only what neither the documents nor the code show, such as who uses the product or which qualities win; never ask for the stack, the folders, or a pattern that the files show. In **Rounds of proposals**, propose as each decision what the code already does when it suits the project, and say so in its **Why**; where it does not, such as business logic and SQL mixed in the HTTP handlers, propose the best practice instead and say what in the code differs. What the code does differently from the approved decisions goes in **Known gaps**, as **Write the files** says.

Then settle with the user what the project needs, in one message, before proposing any decision. Start with a short summary of what the documents say, naming each one you read. Ask what they leave open: what the product is for, who uses it and how, where it runs, the constraints it has, such as budget, team, deadlines, or regulations, which qualities win when they conflict, such as speed of delivery, cost, performance, or security, and what the first delivery is: the current cut, which this architecture decides for. Recommend an answer only where the documents point to one. When the repository says nothing about the project, ask about it and recommend nothing. This message proposes no stack, no structure, and no other decision of the architecture; those come in **Rounds of proposals**.

From the answers, list the items that the current cut needs decided. Take them from the topics below only where they apply, and add another only when the cut needs it, such as offline sync when the first delivery must work without a network. A capability planned for after the cut, such as sync across devices, a web client, or another product feature, is not an item: it appears only as a constraint on a decision the cut needs, such as keeping IDs that a later sync can merge, or as a line of the index's **Deferred** section, as [Index](../../docs/architecture-format.md#index) shows.

| Topic | Decisions |
|---|---|
| Product | Purpose, users, constraints, and which qualities win when they conflict |
| Stack | Languages, frameworks, main libraries, and hosting |
| Structure | Architectural style, folders, and what may depend on what |
| Logic and data | Where each kind of logic lives, and the rules for who owns data and where it is stored |
| Boundaries | APIs, external systems, authentication, and secrets |
| Shared patterns | Errors, logging, configuration, and state |
| Tests | Levels, what each one proves, and where they live |
| Delivery | Environments, and how the project is built and released |

Every project decides its stack and its structure. Leave out what the project does not have, and say why: a desktop app with no server has no API to host, and a library has no environments to deploy to. Show the list, with the decisions of each item, and ask the user to confirm it, add to it, or remove from it. Challenge an answer that conflicts with the documents or with another answer, as [partnership.md](../../docs/partnership.md) describes, before building on it.

## Rounds of proposals

Decide the confirmed items in rounds, since later decisions depend on earlier ones: the structure depends on the stack, and where the logic and data live depend on the structure. Each round proposes every decision that no longer depends on an open one, all of them in one message. A decision proposed in a round is still open until the user approves it, so nothing that depends on it is proposed in the same round. The first round proposes only the stack and the decisions that do not depend on it; propose nothing that relies on an unapproved stack, such as the structure or the folders. The round after the stack is approved proposes the structure and what else the stack alone unblocks, but nothing that places code in the structure's folders, such as where each kind of logic, data, or test lives: those wait for the round after the structure is approved.

For each decision, propose one answer: the simplest practice for this project's kind and technologies that meets what the current cut needs. Say why it suits this project, naming the need of the cut it serves, tied to its purpose, users, and constraints, and what it costs. A pattern that no need of the cut asks for, such as messaging between parts that do not react to each other yet, event sourcing, or an extra layer in every feature, is not proposed: it goes to the index's **Deferred** section with the condition that would bring it, and the round says so in one line.

When the user points to a reference, such as their own template or another project, take from it only what the current cut needs, under the rule above, and adapt its names and conventions to this project's stack instead of copying them. In the round, list in one line each the parts of the reference left out, and why.

For every proposal, say why it suits this project and what it costs. Write these as a **Why** line and a **Cost** line under every proposal, in every round, including small decisions, ones that place things in folders, and ones proposed anew, which state their **Why**, **Cost**, and **Source** again for the decisions as they now are, never "as approved" or "unchanged"; when it costs little, say what little it costs, such as one more file to keep. They are what lets the user weigh the proposal, so keep them even when asked for short answers. Do not list alternatives. Keep the ones you weighed for the ADRs, and show them only when the user asks for them. The user approves, changes, or replaces each proposal: a changed proposal or the user's own answer is the decision, and is not proposed again.

After each answer, before the next round:

- **Check it.** Compare the answer with the decisions already settled and the project's constraints, as **Challenge** in [partnership.md](../../docs/partnership.md) describes. When it conflicts, such as a cloud database for a desktop app settled to work offline with no server, or a paid service on a zero budget, name both sides and propose a resolution. Do not build on the answer until the user settles the conflict.
- **Work out again what is open.** An answer can add a decision, remove one, or reopen ones that relied on it. When a settled decision changes, such as the stack, name each decision that relied on it as open again and propose it anew in the next round, in full, with its own **Why**, **Cost**, and **Source**, as any proposal. Keep as they were the decisions that did not rely on it, such as the product's purpose and constraints, and do not raise them again.

The rounds end when every confirmed item is decided.

## Current practice

Practices change, so look them up in each run; the plugin keeps no catalog of them. Before each round, search the web with the web tools, WebSearch and WebFetch, for the current recommended practice of each decision in it, for this project's kind and technologies, such as a framework's own guide to its layout. Prefer the official documentation of a technology, then well-known published references.

The web tools are the only way this skill reaches the web. Never fetch a page through the shell or any other tool, such as `curl`, `wget`, or `Invoke-WebRequest` through Bash or PowerShell: when WebSearch and WebFetch are denied or missing, the web is not available to this run, as the user chose.

Under every proposal, after **Why** and **Cost**, write a **Source** line in one of these two forms, and no other, such as the user's answers or the README:

- **A practice.** When the proposal follows a published practice, such as a framework's recommended layout, vertical slices, or clean architecture, name it and link the URL of the page that you opened or found in this run and that supports it. A proposal that names a practice anywhere, such as expand and contract for migrations, follows it: look that practice up too, and link it. Copy the URL exactly as a search result or a fetched page of this run gives it: never one remembered from before, and never one that you built or edited, even to fix it.
- **Own judgment.** When no page found supports it, or the web tools are not available or fail, write that the proposal is the skill's own judgment, and why it holds for this project. Do not link a source. While the web tools work, do not name a published practice in it either; without them, a proposal may name one, and is still the skill's own judgment.

When the web tools are not available at all, say so once at the start of the round, and every proposal of it is the skill's own judgment. Keep the source of each decision for the files: it is the link that **Write the files** gives a decision that follows a best practice, and a decision of the skill's own judgment links none.

## Write the files

Turns the decisions into the files of [docs/architecture-format.md](../../docs/architecture-format.md) and shows them for approval. Write nothing, not a file and not a folder, until the user approves them.

1. **Find where they go.** Look for an unlinked index by name, as [Finding the architecture](../../docs/architecture-format.md#finding-the-architecture) says: list the root and `docs/` for `ARCHITECTURE.md` or `architecture.md`, without opening other documents. When one exists, it is the index: keep its sections, add the ones of the format that it lacks, and create no `ARCHITECTURE.md`. Otherwise the index is `ARCHITECTURE.md` in the root. Then list the folders for existing ADRs by name, such as `docs/adr/`, `doc/adr/`, `docs/decisions/`, or `doc/decisions/`. When they exist, the new ADRs go in that folder, in the format of its existing ADRs, numbered after the highest one, and the existing ADRs stay unchanged. Otherwise they go in `docs/adr/`, from `0001`. The detail files go in `docs/architecture/`, and links are relative to the file that holds them.
2. **Choose the ADRs.** Give an ADR to each decision that is costly to reverse, as [Which decisions get one](../../docs/architecture-format.md#which-decisions-get-one) says. The stack and the structure always get one. A decision the user customized that is cheap to reverse, such as how features share code, gets none, neither its own nor a place in another decision's ADR. **Options considered** are the proposal and the alternatives you weighed in the rounds. Every **Decision** starts with "We use", as the format says. A decision that follows a best practice gets a short ADR that points to its source. Each ADR is `accepted`, dated today, and **Decided by** is `git config user.name` and the login from `gh api user --jq .login`; when either fails, write what you have and say which one is missing.
3. **Write the decisions.** Follow [Decisions and rules](../../docs/architecture-format.md#decisions-and-rules): a decision that follows a best practice is one short line with a link to its source; a decision the user changed or replaced is written in full, with what it allows and what it forbids. Every decision and rule has a one-line reason, every rule names the folders, files, imports, or calls it allows or forbids, and every decision with an ADR links to it. **Stack**, **Map**, and **Rules** hold what applies to the whole project; a topic that needs more gets its own file in `docs/architecture/` and a line in **Details**.

   Before showing the files, check each line of **Stack**, each bullet of **Rules**, and each decision and rule of every detail file, one by one, and fix each one that fails:
   - **A reason.** Each has its own one-line reason, why this project does it. Saying what something is used for, restating the decision, or pointing to a detail file, such as "as [Tests](docs/architecture/tests.md) says", is not a reason.
   - **Its source.** Each that follows a best practice, such as the architectural style, how money is stored, or how logs are kept, links its source in the line itself, even when it also links its ADR.
   - **The code it governs.** Each rule names the folders, files, imports, or calls it allows or forbids, including a rule about data or values, such as how amounts are stored, which currencies may be added, or what logs may hold: name where it applies, such as the amount columns in `src/db/schema/`, the function in `src/shared/money/` that adds amounts, or the calls to the logger. A rule that follows a best practice stays short, but it still names that code and gives its reason.
   - **Its ADR.** Each decision with an ADR links it. A decision the user customized that is cheap to reverse links no ADR and is in none, not even the ADR of the decision it came from, such as the structure's, which records that decision without the user's change.
   - **Detail files** meet the same standard as the index.
   - **No domain concepts.** No line in any file, ADRs included, names a domain concept that exists or will exist, such as an aggregate, entity, bounded context, table, method, or endpoint, even when the product documents name it. A placeholder in a rule's path pattern, such as `features/<aggregate>/<action>/`, is allowed.
   - **Deferred.** When any decision was deferred, the index has a **Deferred** section, as [Index](../../docs/architecture-format.md#index) shows: one line per deferred decision, with the event that reopens it.
   - **Known gaps.** When the code was read in this run, the index has a **Known gaps** section, as [Index](../../docs/architecture-format.md#index) shows: one line for each file or folder where the code differs from the approved decisions, such as SQL inside the HTTP handlers when the rules put it in `src/db/`, with how it differs and which rule it breaks. When the code differs in nothing, the section says so. When the code was not read, no file, ADRs included, has a **Known gaps** section or says anything about the existing code, such as where it departs from the architecture or that its files move into a folder; listing the files by name is not reading the code.
4. **Link it from the agent instructions.** The link to the index goes in `AGENTS.md`, or in `CLAUDE.md` when the repository has only that one. With neither, propose a new `AGENTS.md` with the link.
5. **Show them.** In one message, show: the list of every path you will write, each on its own line, not as a range, and marked new or changed; the full content of each file, where a file that already exists, such as an index found by name or the agent instructions, is its current text read again now with only the lines the decisions change edited, every other line kept as it is; which decisions got an ADR and which did not; and the change to the agent instructions. Ask the user to approve, or to change anything, such as adding an ADR for another decision or removing one. When they change something, update the files, renumber the ADRs so they have no gaps, fix the links, and show them all again.

After approval, write exactly the paths you showed, with the content you showed, line for line, and nothing else, as **Deliver** says. When you find a mistake in a file after approval, such as a line left out, do not fix it in what you write: show the corrected files again and wait for approval. When the run ends before approval, nothing is written.

## Deliver

Commits the approved files in the skill's own worktree, pushes the branch, and opens a pull request, following [docs/git.md](../../docs/git.md). Nothing of it happens before the user approves the files, and the main checkout stays as it was, except for `.git/info/exclude`. Run each command from the repository's root, which `git rev-parse --show-toplevel` gives.

1. **Find where to commit.** When `git rev-parse --verify -q HEAD` fails, the repository has no commit and nothing to start a worktree from: write the approved files in the main checkout, commit them there as step 3 says, push with `git push -u origin HEAD`, and open no pull request. Its branch becomes the default branch of `origin`. Skip the other steps.
2. **Make the worktree.** Run `git fetch origin`. The default branch is the one that `git ls-remote --symref origin HEAD` names. When the branch `docs/architecture` exists neither locally nor on `origin`, add `.worktrees/` to `.git/info/exclude` unless a line already holds it, as [scripts/worktree-create.sh](../../scripts/worktree-create.sh) does, and run `git worktree add -b docs/architecture .worktrees/architecture origin/<default branch>`. When the branch already exists, `gh pr list --head docs/architecture --state all --json number,url,state` decides:
   - **Merged:** remove the worktree with `git worktree remove --force .worktrees/architecture` when it exists, the local branch with `git branch -D docs/architecture`, and the remote one with `git push origin --delete docs/architecture` when it is still there, then make the worktree again.
   - **Open:** give the user the link of the pull request and stop without writing, since two revisions would conflict.
   - **Closed without merge, or no pull request:** ask the user whether to discard the branch. When they agree, remove it as for a merged one and make the worktree again; otherwise stop without writing.
3. **Commit.** Write exactly the approved paths, with the approved content, in `.worktrees/architecture`. Stage only those paths, and make one commit whose message is `docs(architecture): <what was decided>`, such as `docs(architecture): record the stack and structure of Tally`, ending with the attribution lines that your client asks for. Never skip signing or hooks, such as with `--no-gpg-sign`, `-c commit.gpgsign=false`, or `--no-verify`. When the commit fails, such as a signature that cannot be made, tell the user the error, that the files are written in the worktree but not committed, and that solving it is theirs, and stop.
4. **Push and open the pull request.** Run `git push -u origin docs/architecture`, then `gh pr create --base <default branch> --head docs/architecture --title "<the commit's subject>" --body "<the decisions, which got an ADR, and the files>"`. Never merge it: the user reviews and merges. Leave the worktree in place.

## Revise

Changes a recorded architecture, starting from its decisions, which are already settled.

1. **Read what is recorded.** Read the index that the agent instructions link to, each detail file it links to, and the ADRs in its decision records folder. Do not open the business documents or the code again, unless the user asks you to read the code, as **Learn the project** says.
2. **Ask what changes.** In one message, summarize the recorded decisions, one line per item, with the current cut that the index's opening names and its **Deferred** lines, and ask what the user wants to change, and whether the current cut changed, unless their request already says it. Do not ask again about the product, the list of items, or any decision they do not want to change.
3. **Propose only what changes.** Each decision the user wants to change is open, and so is each decision that relied on one of them, such as the libraries, the folders, and how data is stored when the database changes. A new current cut works like a changed decision: an item it now needs, or no longer needs, is open, and so is a deferred decision whose event happened. Every other decision stays as recorded and is not proposed again. Name the ones that stay in one line, so the user can reopen one. Decide the open ones in **Rounds of proposals**, with **Current practice**, as for a new architecture.
4. **Update the same files.** Write and show them as **Write the files** says, with these differences:
   - Change in place the files that hold an open decision. The index stays where it is, each detail file keeps its path, and no file is created beside them unless a new topic needs one. A changed decision is stated as it holds now, not as a history of the change.
   - A changed decision that has an ADR, or that gets one now, gets a new ADR, numbered after the highest one in the folder. The old ADR is never rewritten: only its **Status** line changes, to `superseded by [NNNN](NNNN-<kebab-case-title>.md)`, linking the new one. Each file that linked to the old ADR for that decision links to the new one instead. Every other ADR stays byte for byte as it was.
   - A **Known gaps** section the index already has stays as it is, unless the code is read in this run; then write it again against the decisions as they now are.
   - The agent instructions already link the index, so they stay unchanged.
   - Show only the files that change, marked changed or new. Build each changed file from the recorded one, as **Show them** says, so that every line of it that no open decision touches, such as each entry of the index's **Map**, is shown as it is. Show the full content of each, except the old ADR, of which show only its new **Status** line.
5. **Deliver** them as **Deliver** says, with a commit message that says what changed, such as `docs(architecture): move Tally from SQLite to PostgreSQL`.

## Report

Return the link of the pull request, or of the commit when the repository had none before, the files written, and the decisions that got an ADR. When the run stops before approval, say so, and that nothing was written.
