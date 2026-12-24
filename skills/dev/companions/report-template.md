# Batch report template

Written by the checkpoint to `<plans>/R<NNN>-<slug>/batches/R<NNN>-B<NNN>.report.md`
(timing + no-report-no-accept: `run.md § Checkpoint`). Fill every
section; write "none" rather than omitting one - an empty heading reads
as a skipped step.

```markdown
# R<NNN>-B<NNN> report - <one-line batch theme>

batch-branch: batch/R<NNN>-B<NNN>
base: <default branch>@<sha at pre-flight>
state: <branches merged>/<branches planned>, full tier <on CI | green | red>

## Branches

### <prefix>/<slug> (<task-id>)
- commits: <n> (<first sha>..<last sha>)
- tests: <command + summary line, e.g. "npm test: 124 pass / 0 fail">
- review findings: <each finding + resolution: fixed in <sha> |
  queued judgment call | dismissed (reason); or "folded into batch review (small branch)">
- task report: <open items count, or "none">

## Batch review (full diff vs base)

- cross-branch findings: <interactions invisible to per-branch review:
  semantic conflicts, duplicated helpers, divergent conventions -
  each + resolution; findings in folded branches attributed per branch>
- fixes applied on batch branch: <shas + one-liners, or "none">
- full tier: <"on CI", or the local run's results where the project
  declares no `CI wait:` line (`batch.md § Batch close` 3)>

## Docs coherence

- CHANGELOG: <entries from all branches read as one release block?
  reworded items, dedupes>
- README: <surface changes consistent?>

## Cost

- total subagent tokens: <N> (implementer: <n> / reviews: <n> /
  other: <n> - attribute where logs distinguish roles; collapse
  unattributable into "other")
  prior-batch baseline: <tokens> / <commits>
- seat prompt sizes (wc -w, definition + dispatch): implementer <before> →
  <after> (prior-batch baseline: <implementer>)
- defect outcomes: review findings surfaced: <n> fixed / <n> queued /
  <n> dismissed

## R acceptance criteria

<per criterion of this R's `requirements.md`: verified (one-line
evidence) | still pending (which event verifies it); or "all
previously verified">

## Supervisor decisions

<the queued calls the supervisor resolved and the acceptance questions
the user answered (`run.md § Seats`, `§ Question resolution`), each
with the chosen option and rationale, carried in at checkpoint; or
"none" when there were none>

## Judgment calls for checkpoint

<numbered list of deferred decisions, each tagged implementation or
design, with options and a recommendation; implementation-tagged
calls a supervisor may resolve into `## Supervisor decisions`,
design-tagged await the user; or "none">
```
