## Implementer

- Item 2: `finish.md § 3` step 4 also changes, its "suite run" now the full tier's one run, so the verify starts no second one; the opt-in `.githooks/pre-push` still runs the test suites at each push of this repository, which the item does not name.

## Review

- [ ] Item 2: the pre-push hook still runs every test suite locally right before CI does - .githooks/pre-push
