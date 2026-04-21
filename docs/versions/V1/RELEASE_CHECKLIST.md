# RoleForge V1 Release Checklist

> See [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V1/BDD.md) for the launch contract, [QA_MATRIX.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V1/QA_MATRIX.md) for validation coverage, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for ID usage.

## Purpose

This checklist is the final release gate for V1.

Use it when deciding whether RoleForge is ready to ship `V1 - Application OS`.

## RC-01 Quality Bar Gate

- `RC-01-01` [PASS] `V1B-QB01` No normal-use data loss has been verified.
- `RC-01-02` [PASS] `V1B-QB02` Core local workflows operate offline reliably.
- `RC-01-03` [PASS] `V1B-QB03` AI failures do not destroy user work.
- `RC-01-04` [PASS] `V1B-QB04` Destructive actions are recoverable or explicitly confirmed.
- `RC-01-05` [PASS] `V1B-QB05` Core flows are understandable without docs.
- `RC-01-06` [PASS] `V1B-QB06` Imports do not silently create low-trust records.
- `RC-01-07` [PASS] `V1B-QB07` Exports do not mutate internal records.
- `RC-01-08` [PASS] `V1B-QB08` Local data remains private by default.

## RC-02 P0 Behavior Gate

- `RC-02-01` [DONE] `V1B-F01` first-run experience is intentional and guided.
- `RC-02-02` [DONE] `V1B-F02` local persistence behavior is validated.
- `RC-02-03` [DONE] `V1B-F07` templates behave like a shipped feature.
- `RC-02-04` [DONE] `V1B-F08` template application is explicit and non-destructive.
- `RC-02-05` [DONE] `V1B-F09` at least one trustworthy import path is live end to end.
- `RC-02-06` [DONE] `V1B-F10` import review happens before questionable commits.
- `RC-02-07` [DONE] `V1B-F11` duplicate warning exists for strong matches.
- `RC-02-08` [DONE] `V1B-F15` cover letter drafting, review, and save/export are usable.
- `RC-02-09` [DONE] `V1B-F16` AI inputs are visible enough to support trust.
- `RC-02-10` [DONE] `V1B-F17` backend state and limitations are visible.
- `RC-02-11` [DONE] `V1B-F18` application attachments are implemented and durable.
- `RC-02-12` [DONE] `V1B-F19` notes and timeline metadata support responsible tracking.
- `RC-02-13` [DONE] `V1B-F20` validation and empty states feel assistive.
- `RC-02-14` [DONE] `V1B-F21` safe recovery behavior is verified.
- `RC-02-15` [DONE] `V1B-F22` failure handling is visible and non-destructive.
- `RC-02-16` [DONE] `V1B-F23` export and portability behavior is verified.
- `RC-02-17` [DONE] `V1B-F24` responsiveness is acceptable in normal use.
- `RC-02-18` [DONE] `V1B-F31` launch readiness review is complete.

## RC-03 QA Gate

- `RC-03-01` [PASS] `docs/versions/V1/QA_MATRIX.md` has no `P0` items left without an owned validation path.
- `RC-03-02` [PASS] highest-value deterministic tests are passing.
- `RC-03-03` [PASS] required manual QA passes have evidence recorded.
- `RC-03-04` [PASS] known launch blockers are either resolved or explicitly waived.

## RC-04 Scope Discipline Gate

- `RC-04-01` no out-of-scope automation was added to force perceived completeness.
- `RC-04-02` V1 remains focused on application workflow completion.
- `RC-04-03` later-version ideas did not displace P0 trust behaviors.

## RC-05 Final Release Decision

V1 is ready to ship only when:

- the quality bar is met
- the P0 behavior set is satisfied
- the QA matrix has supporting evidence
- remaining known issues do not break the V1 trust model
