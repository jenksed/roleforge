# RoleForge V4 Release Checklist

> See [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V4/BDD.md) for the launch contract, [QA_MATRIX.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V4/QA_MATRIX.md) for validation coverage, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for ID usage.

## Purpose

This checklist is the final release gate for V4.

Use it when deciding whether RoleForge is ready to ship `V4 - Opportunity Intelligence + UX Simplification`.

## RC-01 Quality Bar Gate

- `RC-01-01` [ ] `V4B-QB01` Fit scores reflect only grounded evidence — no invented signals.
- `RC-01-02` [ ] `V4B-QB02` Gap detection is traceable to real job requirements, not fabricated gaps.
- `RC-01-03` [ ] `V4B-QB03` All V1-V3 data is intact and accessible after UX changes.
- `RC-01-04` [ ] `V4B-QB04` Intelligence features degrade gracefully when evidence is sparse.
- `RC-01-05` [ ] `V4B-QB05` Navigation changes do not hide or remove access to existing functionality.
- `RC-01-06` [ ] `V4B-QB06` Core flows and intelligence features operate without network access.
- `RC-01-07` [ ] `V4B-QB07` All scoring and recommendation surfaces can be dismissed by the user.

## RC-02 P0 Behavior Gate

- `RC-02-01` [ ] `V4B-F01` Fit scoring is live and displays score with explanation in application detail.
- `RC-02-02` [ ] `V4B-F02` Opportunity queue is live with fit-based sorting and visual priority distinction.
- `RC-02-03` [ ] `V4B-F03` Gap detection is live with matched/partial/unmatched buckets and actionable suggestions.
- `RC-02-04` [ ] `V4B-F05` Navigation simplification reduces step count for common tasks.
- `RC-02-05` [ ] `V4B-F06` Workflow streamlining retains defaults and shows step progress in multi-step flows.
- `RC-02-06` [ ] `V4B-F07` Information hierarchy puts key fields above the fold in application detail.
- `RC-02-07` [ ] `V4B-F08` All empty states show specific guidance and one concrete CTA.
- `RC-02-08` [ ] `V4B-F11` Command palette opens via ⌘K, finds items by name, and triggers actions.
- `RC-02-09` [ ] `V4B-F12` Keyboard shortcuts are defined, discoverable in menus, and conflict-free.
- `RC-02-10` [ ] `V4B-F13` Inline status and note editing works from list and queue views.
- `RC-02-11` [ ] `V4B-F14` All async surfaces use a consistent non-blocking feedback pattern.
- `RC-02-12` [ ] `V4B-F15` Intelligence surfaces have tooltips; self-explanatory controls do not.

## RC-03 QA Gate

- `RC-03-01` [ ] All P0 behaviors in `docs/versions/V4/QA_MATRIX.md` have an owned validation path.
- `RC-03-02` [ ] Highest-value deterministic tests are passing: fit scoring, gap detection, queue sort, recommendation logic.
- `RC-03-03` [ ] Required manual QA passes have evidence recorded for navigation, hierarchy, empty states, and regression.
- `RC-03-04` [ ] V1 regression suite passes: persistence round-trip, import flows, cover letter export.
- `RC-03-05` [ ] Known launch blockers are either resolved or explicitly waived with rationale.

## RC-04 Scope Discipline Gate

- `RC-04-01` [ ] No out-of-scope intelligence was added: no cloud data, no external signals, no autonomous actions.
- `RC-04-02` [ ] UX changes did not break or lose V1-V3 learned workflows.
- `RC-04-03` [ ] P1 items deferred cleanly without blocking P0 ship.
- `RC-04-04` [ ] No speculative V5+ features were introduced under the V4 banner.

## RC-05 Final Release Decision

V4 is ready to ship only when:

- the quality bar is met
- all P0 behaviors are satisfied
- the QA matrix has supporting evidence
- the V1 regression suite passes
- remaining known issues do not break the V4 trust model or any V1-V3 foundation
