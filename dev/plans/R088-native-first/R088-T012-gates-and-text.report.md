## Implementer

- Item 2: `finish.md § 3` step 4 also changes, its "suite run" now the full tier's one run, so the verify starts no second one; the opt-in `.githooks/pre-push` still runs the test suites at each push of this repository, which the item does not name.
- Item 6: the README's opening already ran no inline enumeration, so only § Contents changes; prose past § Contents still runs a few, the declarations sentence and the "home owning its kind" one in § DEV artifacts among them.

## Review

- [ ] Item 2: the pre-push hook still runs every test suite locally right before CI does - .githooks/pre-push
- [ ] Item 6: prose past § Contents still runs inline enumerations, § DEV artifacts among them, outside the opening and rows the item names - README.md
- [x] Item 7: the guard list understates what `git add` scans, and nests a push to the default branch as if only one made from it were blocked - README.md:428
- [x] Item 7: the guard doc-sync pair names no README section, so the next guard change would miss it - MAINTENANCE.md:159
