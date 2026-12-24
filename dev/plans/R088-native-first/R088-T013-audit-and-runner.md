---
task: R088-T013
type: mnt
mode: normal
---

- [ ] The boundary verification lists the MR/PR's changed paths after its
  last push, with `git diff --name-only <default>...<branch>`, and the merge
  class is read from that list; `/dev ship` lists them the same way.
  Approach: a check 4 in `run.md § Boundary verification`, 3 keeping its
  number, § Merge or ask reading it; `finish.md § 3` step 5 citing it; the
  stale `4` in `toolchain.md § State check` becomes 3.
- [ ] `worker-workspace.sh config-clone` fails, installing nothing, when the
  host's clone cannot be fetched or fast-forwarded; today it installs the
  stale clone and exits 0. Approach: `config_clone`'s update branch and its
  dry-run text, then a case in `scripts/test/` with a diverged clone, in a
  suite of its own: `worker-workspace.test.sh` is at 299 of 300 lines.
- [ ] One command on the user's machine starts a remote runner,
  `provision-worker.sh runner <project-dir>`: over the tunnel it stops if
  `runner-<project>` is live or the checkout is dirty or off its trunk, runs
  `config-clone`, starts Variant B's `tmux` line and confirms the session is
  up. Approach: beside `push_scripts`, `--dry-run` included, remote text from
  one function; `provision-worker.test.sh`'s recorder for the cases.
- [ ] Variant B starts the runner by that command and says the host's
  `~/.claude` is refreshed first, through `config-clone`, `~/.claude` being an
  install and no checkout. Approach: `supervisor-runbook.md` Variant B steps 2
  and 3, the `tmux` line kept for a host those scripts did not provision; the
  table of `skills/worker-host/SKILL.md`, its body at 299 of 300 words.
- [ ] The weekly audit is scheduled, by the runner and no seat: it asks the
  user to confirm the prompt, day, time and a first run, then creates it with
  `/schedule` on this repository, no connectors, and starts that run, which
  ends in a plan PR or no finding. Approach: `MAINTENANCE.md § Weekly audit`
  gains the day and time, the prompt as confirmed, and that an edit to it
  needs `/schedule update`.
- [ ] Complete the branch: cleanup (stale/temp data), mark plan complete,
  mark the task `[x]` in the R's `tasks.md` plus any release-plan entry,
  delete the `### R088-T013` backlog block, run the R's closure check, this
  being its last open task, commit, the resolved task report included.
  (Batch members: the task mark rides the batch branch.)
