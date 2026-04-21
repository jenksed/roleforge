# RoleForge V3 Release Checklist - Persona Engine

> See [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V3/BDD.md) for the launch contract, [QA_MATRIX.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V3/QA_MATRIX.md) for validation coverage, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for ID usage.

## Purpose

This checklist is the final release gate for V3.

Use it when deciding whether RoleForge is ready to ship `V3 - Persona Engine`.

## RC-01 Quality Bar Gate

- `RC-01-01` `V3B-QB01` Lane switching has not caused data loss in any test pass.
- `RC-01-02` `V3B-QB02` Existing personas without V3 fields remain fully functional after upgrade.
- `RC-01-03` `V3B-QB03` "Show All Lanes" always restores the full application list.
- `RC-01-04` `V3B-QB04` Scoped templates do not break existing applications that applied them before scoping.
- `RC-01-05` `V3B-QB05` Persona positioning used in AI drafts is visible in the draft context summary.

## RC-02 P0 Behavior Gate

- `RC-02-01` `V3B-F01-S01` Value Proposition and Core Narrative fields exist on personas and persist across restarts.
- `RC-02-02` `V3B-F01-S02` Target Seniority is passed as a signal to job fit analysis and resume review.
- `RC-02-03` `V3B-F01-S03` One-time positioning nudge appears for existing personas without V3 fields and does not reappear after dismissal.
- `RC-02-04` `V3B-F02-S01` Templates can be scoped to a persona and are filtered correctly in the application workflow.
- `RC-02-05` `V3B-F02-S02` Evidence bank search prioritizes bullets for the active persona's context.
- `RC-02-06` `V3B-F02-S03` Scoped templates do not alter existing applications that applied them before the scoping change.
- `RC-02-07` `V3B-F03-S01` Sidebar lane switching filters the application list to the active persona's applications only.
- `RC-02-08` `V3B-F03-S02` New applications automatically inherit the active persona when a lane is selected.
- `RC-02-09` `V3B-F03-S03` "Show All Lanes" toggle is persistently visible in the application list when a lane filter is active.
- `RC-02-10` `V3B-F03-S04` Active lane label or badge is visible in the application list when filtering is on.
- `RC-02-11` `V3B-F04-S01` Persona tone and emphasis preferences appear as constraints in AI prompts.
- `RC-02-12` `V3B-F04-S02` Value Proposition is visible in the draft context summary when a draft is generated.

## RC-03 QA Gate

- `RC-03-01` `docs/versions/V3/QA_MATRIX.md` has no P0 items without a passed validation path.
- `RC-03-02` Migration smoke test passes against a snapshot created before V3 fields were added.
- `RC-03-03` `AppStore` lane filter unit tests are passing.
- `RC-03-04` AI prompt snapshot tests confirm persona positioning (Value Prop, tone) reaches the model.
- `RC-03-05` Manual QA evidence is recorded for Show All Lanes behavior, active lane indicator, and the one-time positioning nudge.

## RC-04 Scope Discipline Gate

- `RC-04-01` V3 focuses on persona identity, lane switching, and scoped resources — no V4 opportunity intelligence was added.
- `RC-04-02` No public-facing or collaborative persona features were introduced.
- `RC-04-03` V2 trust and grounding behaviors remain intact — V3 builds on V2, not around it.
- `RC-04-04` Lane gap analysis (V3B-F05) is either shipped as a simple heuristic or explicitly deferred to a patch — it does not block V3 launch.

## RC-05 Final Release Decision

V3 is ready to ship only when:
- the quality bar is met
- all P0 behaviors are verified
- the QA matrix has supporting evidence for lane switching, Show All Lanes, and migration
- existing V1/V2 workflows are not broken by persona model changes
