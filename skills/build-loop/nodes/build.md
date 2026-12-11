# Build

Make the locked tests pass by building what the brief describes, and nothing more.

1. Read the brief, the locked tests, and the code that you will change. The plan is already made and approved, so do not plan the work again.
2. Build it. Follow the [engineering principles](../../../docs/engineering-principles.md) that the table marks for build, and what P2 and P3 mean in practice.
3. Add unit tests for logic that is complex. They are yours, and they are not locked.
4. Run the locked tests with their command until they pass, and the repository's checks that are quick, such as its linter. The full suite runs later.
5. Commit, following the repository's conventions, or [docs/git.md](../../../docs/git.md) when it has none. Leave nothing uncommitted, and ignore no file only to hide it.

If everything already works, change nothing and say so in the evidence.

## Locked tests

Never change, delete, rename, or skip a locked test, not even its formatting. A script compares them and undoes any change. If one is wrong, build what the specification asks, and stop with a `decision` only if the test cannot pass that way. In that question, say which expectation is wrong and what the specification says.

## When there are open findings

Solve every one of them at its cause, and look for the same mistake in the rest of this work. Correct only what the findings name: a change that no one asked for can bring a new problem. Do not argue with a finding in the code. If you think that it is not a problem, leave the code as it is and say why in `departures`; the next review decides.

If the reason that you start is a conflict, merge the branch that it names, and keep what both sides do.
