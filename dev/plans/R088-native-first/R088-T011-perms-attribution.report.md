## Implementer

- Item 2: the retry sits in the `git-workflow.md § Merge order` bullet, not `§ Merge policy`, so the row and the plan cite `§ Merge order`; this repository's pre-flight (`--supervisor AI --runner-mode auto`) reports `missing Bash(sleep:*)` until the user's `--apply`.
- Item 3: `preflight-permissions.test.sh` sat at the 300-line cap too, so its partial-template case moved to `preflight-permissions-toolchain.test.sh`, which reads the declared set's other source, to make room for case 6c.
- Item 5: what a push sends is read as each refspec's source, else HEAD, so a `--all`, `--mirror` or `--tags` push is judged by HEAD alone; the test is `dev-trailer-guard.test.sh`, `dev-push-guard.test.sh` holding the force and trunk rules.
