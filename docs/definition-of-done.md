# Definition of done

A story is done when every item below is true, each with evidence. What matters most is that the tests pass and that the verification, which uses the product as the user would, succeeds.

1. All locked tests and checks pass, and they match their hashes.
2. The verification succeeded.
3. Every requirement and scenario is met, with evidence.
4. The repository's other tests pass, except those that failed before the story.
5. Every task is marked as done in `tasks.md`, and any departure from the design is recorded.
6. The engineering principles were followed, as the review checks; P1 is checked by the repository's architecture tests, when it has them.
7. Every finding is `fixed` or `withdrawn`.
8. The change follows the repository's conventions, including [git.md](git.md), and merges into the default branch without conflicts.

Scripts read this list, so each item stays on one line. [The build record](build.md#words) says which node answers each one.
