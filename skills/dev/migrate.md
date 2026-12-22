# Migrating to DEV

Bring an existing project under DEV. Always run § 1 Inventory, then
route. DEV artifacts live at the declared paths (`plan.md § Where
things live`); probe `<plans>` - its default, absent a declaration -
and the legacy `.claude/` locations before classifying:

- **Legacy / non-canonical** - the artifacts tree deviates from
  `layout.md` (lowercase foundational files, `REQ-XXX`, flat
  `tasks.md`): canonicalize per `companions/legacy-migration.md`, then
  route as `.claude/`-layout.
- **`.claude/`-layout** - anything canonical still under
  `.claude/plans/` or `.claude/docs/`, whether or not `<plans>` also
  exists (a both-trees state is a partial migration; a destination that
  already exists is a collision `root-migration.md § 1` reports):
  relocate onto `<plans>` per `companions/root-migration.md` (report
  the moves and rewrites, apply on approval), then treat as
  Already-DEV. This class takes precedence over Already-DEV.
- **`dev/docs/`-layout** - plans already on `<plans>` but docs under
  `dev/docs/` with no `Docs:` line: offer the move to `<docs>` per
  `companions/root-migration.md` or declare `dev/docs/` as the home
  kept (`companions/declarations.md § Declared paths`), the user's
  call; the declaration is written either way. Then treat as
  Already-DEV. Takes precedence over Already-DEV.
- **Fresh** - no artifacts anywhere: nothing at `<plans>` or `<docs>`
  and no `plans/` or `docs/` under `.claude/`. Reverse-engineer
  requirements + design from code, then layer planning infrastructure
  (steps 2–9).
- **Already-DEV** - canonical R-rooted `<plans>/ROADMAP.md`: pre-TBD → TBD
  migration (`companions/tbd-migration.md`; approval-gated - the agent executes
  each approved step; host-side settings stay the user's); TBD-conformant →
  conformant, no changes. Either way, check the id/archival schema: a project on
  the legacy global T-id scheme adopts composite ids for NEW tasks
  (`plan.md § ID format`, the convention's one home); legacy ids stay
  frozen, never renumbered. Draining the stock - archive closed work, compact
  living docs, gate accretion (`plan.md § Archival`, `rules/writing-artifacts.md
  § State the present`) - is proposed as a docs-reconcile initiative, never done
  inline during migration. The accretion gate in that proposal reuses the
  shipped `.claude/scripts/ci/check-accretion.sh` (placed by `install-dev.sh
  --project`) - tune its `MARKERS` list, never rewrite the check; the tuned
  copy is then the project's, which later installs leave in place and list.

  **Stale declarations** - a project set up before the paths were
  declared may carry a `- DEV artifacts root:` or `extended-docs:` line
  in `CLAUDE.md`, or `<root>` and "artifacts root" wording in its own
  docs. Report each hit with its rewrite - the root line to `- Plans:`
  naming the plans tree under it, an `extended-docs:` path to `- Docs:`
  as the home kept, a `docs/` beside it a collision
  (`companions/root-migration.md § 1`); apply on approval.

## 1. Inventory

Check existing: `CLAUDE.md`, `README.md`, `CHANGELOG.md`, language/stack,
build/test/lint commands, CI config, open branches, `<docs>`,
`<layout>`, the `## Layout` block. Cross-check against `layout.md` and
report gaps.

`git check-ignore -q .claude` exits 0 → activate untracked mode for
the rest of the migration (flag + deltas:
`companions/untracked-claude.md`).

## 2. Requirements

Read README + code. Ask user 3–5 clarifying questions. Write
`.claude/REQUIREMENTS.md` with
`approved: pending` per `templates.md
§ Foundational`. **Block on user approval** - then update `approved:` to
`yes`.

## 3. Design

Document module boundaries, data/control flow, architectural decisions.
Write `.claude/DESIGN.md` (≤1000 words inline). User approves.

## 4. CLAUDE.md alignment

Ensure project `CLAUDE.md` has `## Conventions` (release-routine,
publish-external, `comments:`, `review:` where the project sets the
review's cost - `companions/verification-policy.md § Models` - and a
`<docs>/index.md` pointer if the docs layer is used; a missing
`comments:` line is asked as `start.md § 3` asks it) + stack, base
branch, and that the project's instructions, the root `CLAUDE.md` or
`.claude/CLAUDE.md`, hold an `## Agent toolchain`
section (VCS host + build/test/lint/change-request/state-check/CI
wait commands - `companions/declarations.md`) and a `## Layout` section
after `## Supervision` where present and after `## Agent toolchain`
otherwise, backfilled from the inventory (`companions/declarations.md
§ Declared paths`); backfill any that are absent, each key once across
the two files, and write `<layout>`
from `git ls-files` (`layout.md § Layout file`). Propose deletion of
any restated global rules. Keep it within the `rules/claude-md.md`
limits (§ Content, § Size and structure).

Under `release-routine: yes`, add `## [Unreleased]` to the CHANGELOG when
absent: above the newest entry when one exists, else the `start.md § 3` seed.

## 5. Quality infrastructure

Check inventory against the baseline: lint configured + a passing smoke
test + CI running lint + tests on every MR/PR. Ask before changing
existing config. If user defers any item, record
`quality-deferred: true` in `CLAUDE.md § Conventions`.

For contributors without a global toolset, install it into their
`~/.claude` from a clone of the framework repository (`install-dev.sh`),
or ship a project copy at `.claude/skills/dev/` - skill
precedence means a personal copy wins and a project copy serves no-global
contributors. A `--project` install into a git repo appends the plan-text
gate (`check-plan-text.sh`), then the code-size gate (`check-code-size.sh`),
to the `Test (fast):` line, else the `Test:` line, in whichever of the root
`CLAUDE.md` and `.claude/CLAUDE.md` holds it, or prints the line to add,
with both gates and naming both files, when neither exists, and prints that
the project's CI must run the fast tier; it edits no CI config, so wire the
baseline's CI to run the fast tier. It appends each gate only where the
line does not name it yet, so a re-install adds a missing one.

## 6. Backfill plans

Create `<plans>` with `ROADMAP.md` (per-R `tasks.md`, created
lazily). Ask about ongoing work → initiatives (R<NNN>) and open tasks
(composite ids, `plan.md § ID format`) in their R's `tasks.md`.
Known bugs or tech debt → R stubs per `plan.md
§ Referential integrity`.

## 7. Docs adoption

If the project keeps `<docs>` feature docs (`layout.md § Docs`), run
the docs-adoption procedure (`companions/docs-adoption.md`) - audit, build,
and workflow correction - to bring them onto the doc-first convention.

## 8. Commit

Deliver adoption artifacts via a short-lived branch + MR/PR
(`git-workflow.md`) - `main` already exists, so no bootstrap exception;
separate commits per category (untracked mode deltas:
`companions/untracked-claude.md`).

## 9. Next

Propose a task from a per-R `tasks.md` → `/dev plan <task-id>`.
