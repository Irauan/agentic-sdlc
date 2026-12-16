# Purpose

The Agentic SDLC is a personal development kit: an agent-based software factory that holds one engineer's way of working, from understanding a project and choosing its architecture to specifying, planning, building, verifying and shipping. It exists so the process does not have to be reinvented for every new project.

## Who it is for

First, its author and the author's projects. Anyone can install it, but it carries the author's opinions, grounded in market best practices, rather than a neutral standard.

## The ideal day

The engineer adds a task to the board, or talks with the agent. The agent creates the GitHub issues with their specification and plan, then builds, verifies and ships them. The engineer steps in only when a [stop trigger](principles.md#4-autonomy-by-default) fires.

## A laboratory too

The repository is also where the author studies how to build this kind of agent process, so how it is built matters as much as what it delivers.

## The lesson behind it

Skills written without testing them first could not be trusted. Here, no instruction exists unless an eval shows that it improves the result against a baseline, measured over several runs because models are not deterministic.

## Two levels

1. **The product**: reusable skills (onboard, spec, plan, build, verify and the rest) that any project installs.
2. **The skill factory**: the evals that live in this repository and are how those skills are built and changed. They do not ship to other projects.
