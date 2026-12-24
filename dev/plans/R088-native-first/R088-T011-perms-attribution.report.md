## Implementer

- Item 2: the retry sits in the `git-workflow.md § Merge order` bullet, not `§ Merge policy`, so the row and the plan cite `§ Merge order`; this repository's pre-flight (`--supervisor AI --runner-mode auto`) reports `missing Bash(sleep:*)` until the user's `--apply`.
- Item 3: `preflight-permissions.test.sh` sat at the 300-line cap too, so its partial-template case moved to `preflight-permissions-toolchain.test.sh`, which reads the declared set's other source, to make room for case 6c.
- Item 5: what a push sends is read as each refspec's source, else HEAD, so a `--all`, `--mirror` or `--tags` push is judged by HEAD alone; the test is `dev-trailer-guard.test.sh`, `dev-push-guard.test.sh` holding the force and trunk rules.
- Item 6: DEV Customer Data splits off DEV Disclosure, the always-ask list already naming `customer data or disclosure`, so `declarations.md § Supervisor bounds` keeps its text; the environment entry names the `dev` skill's load and a prompt naming a branch plan as what shows a DEV run.

## Answers

- Close review: `DESIGN.md § Self-enforcement` gains the `Claude-Session` push rule on this branch, the user's choice: the doc-sync pair of `MAINTENANCE.md` holds here over the `architecture-changing` flag.

## Review

- [ ] Item 6: `claude auto-mode critique` has not judged the new entries, the user tier still holding the earlier ones - skills/dev/companions/auto-mode.template.json:1
- [x] Item 6: the list of soft_deny entries does not name DEV Disclosure - README.md:93
- [x] Close review: the paragraph on what the installer writes to `settings.json` omits the `attribution` setting - README.md:339
- [x] Close review: the list of what the guards block omits the `Claude-Session` push rule, a doc-sync pair of `MAINTENANCE.md`, on a branch whose plan is not `architecture-changing` - DESIGN.md:107
- [x] Close review: the header comment kept one line unwrapped - hooks/dev-branch-guard.sh:10
- [x] Close review: the deny reason states the rule as `a commit carries no trailer` - hooks/dev-branch-guard.sh:236 - won't fix: the reason uses the wording of `dev-instructions.md § Writing`, which it cites
