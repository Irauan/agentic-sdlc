---
name: architecture
description: Define or revise a repository's architecture with the user, starting from what the product is for and who uses it, deciding the stack, structure, and other items the project needs in rounds of best-practice proposals, and recording them as ARCHITECTURE.md, detail files, and ADRs in a pull request. Show the files and wait for approval before writing.
---

# Architecture

Follow [docs/partnership.md](../../docs/partnership.md) for how you work with the user, and write every file and message about the project in English, as [docs/language.md](../../docs/language.md) requires. What the files say, where they live, and how the architecture is found are in [docs/architecture-format.md](../../docs/architecture-format.md). This skill belongs to no lane and touches no issue or label.

## Input

Run with no arguments to define the repository's architecture, or with a request such as "document what exists" to record the architecture of the code it already has. Find the recorded architecture as [Finding the architecture](../../docs/architecture-format.md#finding-the-architecture) says, by the link in `AGENTS.md`, or `CLAUDE.md` when there is no `AGENTS.md`. When it exists, go to **Revise**. Otherwise, start at **Learn the project**.

## Learn the project

Start from the business, not from the code. Business documents say what the product is for, who uses it, and what they need, such as the opening of the `README.md` or a product brief. Find them by their names, by listing the files without opening them, and read only those. Documents about how the code is built, such as internals, setup, contributing, or API references, are technical: do not open them, and do not open the code, unless the user asks, such as with "document what exists". When a document mixes both, read only its business part.

Then settle with the user what the project needs, in one message, before proposing any decision. Start with a short summary of what the documents say, naming each one you read. Ask what they leave open: what the product is for, who uses it and how, where it runs, the constraints it has, such as budget, team, deadlines, or regulations, and which qualities win when they conflict, such as speed of delivery, cost, performance, or security. Recommend an answer only where the documents point to one. When the repository says nothing about the project, ask about it and recommend nothing. This message proposes no stack, no structure, and no other decision of the architecture; those come in **Rounds of proposals**.

From the answers, list the items that this project's architecture has to decide. Take them from the topics below only where they apply, and add any other the project needs, such as offline sync for an app that works without a network:

| Topic | Decisions |
|---|---|
| Product | Purpose, users, constraints, and which qualities win when they conflict |
| Stack | Languages, frameworks, main libraries, and hosting |
| Structure | Architectural style, folders, and what may depend on what |
| Logic and data | Where each kind of logic lives, who owns which data, and where it is stored |
| Boundaries | APIs, external systems, authentication, and secrets |
| Shared patterns | Errors, logging, configuration, and state |
| Tests | Levels, what each one proves, and where they live |
| Delivery | Environments, and how the project is built and released |

Every project decides its stack and its structure. Leave out what the project does not have, and say why: a desktop app with no server has no API to host, and a library has no environments to deploy to. Show the list, with the decisions of each item, and ask the user to confirm it, add to it, or remove from it. Challenge an answer that conflicts with the documents or with another answer, as [partnership.md](../../docs/partnership.md) describes, before building on it.

## Rounds of proposals

Decide the confirmed items in rounds, since later decisions depend on earlier ones: the structure depends on the stack, and where the logic and data live depend on the structure. Each round proposes every decision that no longer depends on an open one, all of them in one message. The first round proposes only the stack and the decisions that do not depend on it; propose nothing that relies on an unapproved stack, such as the structure or the folders.

For each decision, propose one answer: the best practice for this project's kind and technologies. Say why it suits this project, tied to its purpose, users, and constraints, and what it costs. Write these as a **Why** line and a **Cost** line under every proposal, in every round, including small decisions, ones that place things in folders, and ones proposed anew; when it costs little, say what little it costs, such as one more file to keep. They are what lets the user weigh the proposal, so keep them even when asked for short answers. Do not list alternatives. Keep the ones you weighed for the ADRs, and show them only when the user asks for them. The user approves, changes, or replaces each proposal: a changed proposal or the user's own answer is the decision, and is not proposed again.

After each answer, before the next round:

- **Check it.** Compare the answer with the decisions already settled and the project's constraints, as **Challenge** in [partnership.md](../../docs/partnership.md) describes. When it conflicts, such as a cloud database for a desktop app settled to work offline with no server, or a paid service on a zero budget, name both sides and propose a resolution. Do not build on the answer until the user settles the conflict.
- **Work out again what is open.** An answer can add a decision, remove one, or reopen ones that relied on it. When a settled decision changes, such as the stack, name each decision that relied on it as open again and propose it anew in the next round. Keep as they were the decisions that did not rely on it, such as the product's purpose and constraints, and do not raise them again.

The rounds end when every confirmed item is decided.

## Current practice

Looks up the practices during the run and links the source of each proposal.

## Write the files

Turns the decisions into the files of [docs/architecture-format.md](../../docs/architecture-format.md) and shows them for approval.

## Deliver

Commits the approved files in the skill's own worktree, pushes the branch, and opens a pull request.

## Revise

Changes a recorded architecture, starting from its decisions.

## Report

Return the link of the pull request, or of the commit when the repository had none before, the files written, and the decisions that got an ADR. When the run stops before approval, say so, and that nothing was written.
