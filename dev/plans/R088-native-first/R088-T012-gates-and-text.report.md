## Implementer

- Item 2: `finish.md § 3` step 4 also changes, its "suite run" now the full tier's one run, so the verify starts no second one; the opt-in `.githooks/pre-push` still runs the test suites at each push of this repository, which the item does not name.
- Item 6: the README's opening already ran no inline enumeration, so only § Contents changes; prose past § Contents still runs a few, the declarations sentence and the "home owning its kind" one in § DEV artifacts among them.

## Answers

- Item 2: `REQUIREMENTS.md § Batch delivery` follows the item, the full tier running once, as CI on the batch MR.
- Item 2: the pre-push hook runs the lint alone, changed in this branch with the docs describing it.
- Close review: R088 stays open past this task, R088-T013 taking the missing weekly audit routine and the two unassigned backlog lines.

## Review

- [x] Item 2: the pre-push hook still runs every test suite locally right before CI does - .githooks/pre-push
- [x] Item 6: prose past § Contents still runs inline enumerations, § DEV artifacts among them - README.md - won't fix: a convention binds older text only on request
- [x] Item 7: the guard list understates what `git add` scans, and nests a push to the default branch as if only one made from it were blocked - README.md:428
- [x] Item 7: the guard doc-sync pair names no README section, so the next guard change would miss it - MAINTENANCE.md:159
- [x] Item 2: the batch close still re-runs tests + lint in the requirements - REQUIREMENTS.md:65
- [x] Item 3: a line breaks mid-paragraph - skills/dev/start.md:63
