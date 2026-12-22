---
task: R088-T007
type: mnt
architecture-changing: true
mode: normal
---

- [x] USER: a throwaway saved workflow shows whether one in
  `~/.claude/workflows/` runs by name with `args`, whether `agent()` with
  `agentType` runs a seat on its definition's tools and model, and whether the
  session continues that seat by SendMessage once the run returns. Approach:
  the runner drafts it, the user runs it here, the runner records the output
  under `## Answers` and marks this; a no on continuing halts the branch.
- [x] An implementer's question or acceptance-changing concern continues that
  seat: the runner sends the answer by SendMessage, no revert and no fresh
  seat, the answer still written to `## Answers`; a tier-up rerun and the
  close fixes, which span items, keep a fresh seat. Approach: `run.md
  § Question resolution`, § Dispatch per item 2, § Checkpoint, `branch-plan.md
  § Session boundary`, § Scope discoveries, `agents/dev-implementer.md`.
- [x] The docs gate's mismatch list goes by SendMessage to the doc writer that
  wrote the docs, not to a fresh one. Approach: `run.md § Close` 3 and
  § Seats, `agents/dev-doc-writer.md § Inputs`, `documentation.md
  § Verification gate`.
- [ ] `DESIGN.md` says a seat lives until its follow-ups are answered.
  Approach: `§ Git & delivery model`, where it gives a seat a one-item
  lifetime.
- [ ] Complete the branch: cleanup (stale/temp data), mark plan complete,
  mark the task `[x]` in the R's `tasks.md` plus any release-plan entry,
  commit, the resolved task report included. (Batch members: the task
  mark rides the batch branch.)
