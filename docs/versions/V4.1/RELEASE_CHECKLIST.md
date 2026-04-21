# RoleForge V4.1 Release Checklist

> See [BDD.md](./BDD.md) for the behavior contract, [QA_MATRIX.md](./QA_MATRIX.md) for validation coverage, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for ID usage.

## Purpose

This checklist is the final release gate for V4.1.

Use it when deciding whether RoleForge V4.1 — the usability polish and refactor release — is ready to ship.

V4.1 ships only when all prior behavior is intact and the codebase meets the quality bar defined in the BDD.

---

## RC-01 Non-Regression Gate

All V1–V4 behaviors must remain satisfied after refactoring.

- `RC-01-01` [ ] All V1 P0 behaviors verified unbroken (spot-check via manual QA or existing tests)
- `RC-01-02` [ ] All V4 fit scoring and gap detection behaviors verified unbroken
- `RC-01-03` [ ] Cover letter drafting, review, and save/export still work end-to-end
- `RC-01-04` [ ] Application import (Greenhouse, Indeed, LinkedIn) still works
- `RC-01-05` [ ] Snapshot persistence survives app relaunch with all data intact
- `RC-01-06` [ ] No data loss on upgrade from a pre-V4.1 snapshot

---

## RC-02 Quality Bar Gate

- `RC-02-01` [ ] `V41B-QB02` No file in `Sources/RoleForgeCore/` exceeds 400 lines
- `RC-02-02` [ ] `V41B-QB03` No business logic lives directly in SwiftUI `body` computations
- `RC-02-03` [ ] `V41B-QB05` All existing automated tests pass (`swift test`)
- `RC-02-04` [ ] `V41B-QB06` Status update reachable in ≤2 taps from application list
- `RC-02-05` [ ] `V41B-QB06` Cover letter access reachable in ≤2 taps from application detail
- `RC-02-06` [ ] `V41B-QB07` Application list, persona list, and template list each have actionable empty states
- `RC-02-07` [ ] `V41B-QB08` All AI surfaces show consistent loading, error, and success feedback

---

## RC-03 Structural Completeness Gate

- `RC-03-01` [ ] `V41B-F01` `ApplicationDetailView.swift` is under 150 lines; panels are extracted
- `RC-03-02` [ ] `V41B-F01-S06` `ApplicationDetailViewModel.swift` exists and holds all coordination logic
- `RC-03-03` [ ] `V41B-F02` `AppStore.swift` is under 300 lines; sub-stores are extracted
- `RC-03-04` [ ] `V41B-F02-S04` No view depends directly on a sub-store type (all access goes through `AppStore`)
- `RC-03-05` [ ] `V41B-F03` `NavigationCoordinator.swift` exists; `RootView.swift` is under 250 lines
- `RC-03-06` [ ] `V41B-F04` `HallucinationDetector.swift` exists as a standalone file in `AI/`

---

## RC-04 QA Evidence Gate

- `RC-04-01` [ ] `docs/versions/V4.1/QA_MATRIX.md` has no `P0` items without an owned validation path
- `RC-04-02` [ ] QA-04 regression evidence log has entries for all major slices
- `RC-04-03` [ ] Known issues are documented; none are regressions from V1–V4 behavior
- `RC-04-04` [ ] `swift build -c release` succeeds cleanly

---

## RC-05 Scope Discipline Gate

- `RC-05-01` No new features were added under the guise of "polish"
- `RC-05-02` No new data models or persistence schema changes were introduced
- `RC-05-03` No new AI capabilities or backends were added
- `RC-05-04` No V5 scope work was smuggled into V4.1 refactoring slices

---

## RC-06 Final Release Decision

V4.1 is ready to ship when:

- the non-regression gate is met
- the quality bar gate is met
- the structural completeness gate is met
- the QA evidence gate is met
- the scope discipline gate is met
- no open item in any gate is a regression or a trust violation
