# R088-T010 report

## Review

- [ ] Item 1: the dogfooding skill tags with the tag name as its message, `-m v0.1.0`, not the bare version - skills/dogfooding/companions/finishing.md:19
- [x] Item 2: `plan.md § Archival` archives a release plan "after the release ships", while `release.md` step 7 moves it in the stamp commit, before the merge - skills/dev/plan.md:237
- [ ] Item 4: where no `v*` tag exists `/dev plan release` stops with no task closed, the diff range being empty, and has no last tag to bump (Important) - skills/dev/release.md:55
- [x] Item 3: "left them alone" can read as the release-plan marks, which the batch sets (Suggestion) - skills/dev/batch.md:78
- [x] Item 5: the `comments:` clause "asked as `start.md § 3` asks it" reads as a list item of its own (Suggestion) - skills/dev/migrate.md:78

## Implementer

- Item 4: the release plan belongs to no R, so `git-workflow.md § Trunk`'s `plan/` slug rule also names its branch, `plan/release-vX.Y.Z`, beside the audit's dated one.

## Answers

- Item 4: the no-tag case is fixed in this branch: with no `v*` tag, closed tasks are counted over the whole history and the version offered is `v0.1.0`.
- Item 1: the dogfooding tag message is fixed in this branch, `-m 0.1.0`.
