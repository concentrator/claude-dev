## Implementer

- Item 2: `finish.md § 3` step 4 also changes, its "suite run" now the full tier's one run, so the verify starts no second one; the opt-in `.githooks/pre-push` still runs the test suites at each push of this repository, which the item does not name.
- Item 6: the README's opening already ran no inline enumeration, so only § Contents changes; prose past § Contents still runs a few, the declarations sentence and the "home owning its kind" one in § DEV artifacts among them.

## Review

- [ ] Item 2: the pre-push hook still runs every test suite locally right before CI does - .githooks/pre-push
- [ ] Item 6: prose past § Contents still runs inline enumerations, § DEV artifacts among them, outside the opening and rows the item names - README.md
