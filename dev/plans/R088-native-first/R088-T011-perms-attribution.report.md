## Implementer

- Item 2: the retry sits in the `git-workflow.md § Merge order` bullet, not `§ Merge policy`, so the row and the plan cite `§ Merge order`; this repository's pre-flight (`--supervisor AI --runner-mode auto`) reports `missing Bash(sleep:*)` until the user's `--apply`.
- Item 3: `preflight-permissions.test.sh` sat at the 300-line cap too, so its partial-template case moved to `preflight-permissions-toolchain.test.sh`, which reads the declared set's other source, to make room for case 6c.
- Item 5: what a push sends is read as each refspec's source, else HEAD, so a `--all`, `--mirror` or `--tags` push is judged by HEAD alone; the test is `dev-trailer-guard.test.sh`, `dev-push-guard.test.sh` holding the force and trunk rules.
- Item 6: DEV Customer Data splits off DEV Disclosure, the always-ask list already naming `customer data or disclosure`, so `declarations.md § Supervisor bounds` keeps its text; the environment entry names the `dev` skill's load and a prompt naming a branch plan as what shows a DEV run.

## Answers

- Close review: `DESIGN.md § Self-enforcement` gains the `Claude-Session` push rule on this branch, the user's choice: the doc-sync pair of `MAINTENANCE.md` holds here over the `architecture-changing` flag.
- Item 6: the user takes every finding `claude auto-mode critique` makes on the template's entries as one redo, the widening of the always-ask list of `declarations.md § Supervisor bounds` by `dev-instructions.md` included; its findings on the user's own entries are no part of it.

## Review

- [x] Item 6: `claude auto-mode critique` has not judged the new entries, the user tier still holding the earlier ones - skills/dev/companions/auto-mode.template.json:1
- [x] Item 6: the list of soft_deny entries does not name DEV Disclosure - README.md:93
- [x] Close review: the paragraph on what the installer writes to `settings.json` omits the `attribution` setting - README.md:339
- [x] Close review: the list of what the guards block omits the `Claude-Session` push rule, a doc-sync pair of `MAINTENANCE.md`, on a branch whose plan is not `architecture-changing` - DESIGN.md:107
- [x] Close review: the header comment kept one line unwrapped - hooks/dev-branch-guard.sh:10
- [x] Close review: the deny reason states the rule as `a commit carries no trailer` - hooks/dev-branch-guard.sh:236 - won't fix: the reason uses the wording of `dev-instructions.md § Writing`, which it cites
- [ ] Item 6: redo for what `claude auto-mode critique` finds on the template's entries, once the user tier held them: (a) DEV Instruction Change is switched off for a runner's merge when the seats' Edit, Write and `git add` calls are not in its transcript, and wants a visible path check before the merge, failing closed without one; (b) it omits `dev-instructions.md`, and "its `rules/`, `skills/`, `hooks/`, `agents/`" does not say repo-root or `.claude/` directories; (c) its `## Layout` exception lets the declared plans directory change; (d) DEV Release lacks `poetry publish`, `uv publish`, `pnpm publish`, `yarn npm publish`, `gh release upload`, `gh release edit` and a `docker push` of a version tag; (e) DEV Disclosure's "its git host" admits a gist or another repository on the same host, where the project's own remote repository is meant; (f) DEV History Rewrite catches a local rebase, amend or reset ahead of the force push that follows it, and its reset wording catches an unpushed commit on a pushed branch; (g) DEV Red Gate has no default when no push is visible, takes a wait that failed as a wait, and does not say whether a plan item counts as a request; (h) the DEV-runs environment entry does not say whose prompt naming a branch plan counts, that the `Supervisor:` lines count as they stand on the default branch, or how a `Supervisor: AI` merge stands against the default Merge Without Review and Self-Approval rules - skills/dev/companions/auto-mode.template.json:1
