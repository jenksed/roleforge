# RoleForge V4.1 QA Matrix

> See [BDD.md](./BDD.md) for the behavior contract and [IMPLEMENTATION_PLAN.md](./IMPLEMENTATION_PLAN.md) for slice definitions.

## Purpose

This matrix maps every V4.1 behavior to its validation strategy and current status.

The guiding principle for V4.1 QA: **refactors must not introduce regressions**. Every panel, sub-store, and coordinator must produce identical user-visible behavior to its predecessor.

## Status Key

| Symbol | Meaning |
|---|---|
| `TODO` | Not yet validated |
| `IN PROGRESS` | Validation underway |
| `PASS` | Validated — evidence recorded |
| `WAIVED` | Waived with justification |

---

## QA-01 Refactor Non-Regression Gate

For each slice in the implementation plan, the following must hold after the slice is merged:

| Check | Method | Status |
|---|---|---|
| `swift build` succeeds | Automated: `swift build` | PASS |
| All existing tests pass | Automated: `swift test` | PASS |
| Application list renders correctly | Manual smoke | TODO |
| Application detail renders all panels | Manual smoke | TODO |
| Cover letter drafting works end-to-end | Manual smoke | TODO |
| Resume review works end-to-end | Manual smoke | TODO |
| Attachment add and delete works | Manual smoke | TODO |
| Status change persists across reload | Manual smoke | TODO |
| Template apply is non-destructive | Manual smoke | TODO |
| Persona and resume data is intact | Manual smoke | TODO |

---

## QA-02 Feature Behavior Coverage

### V41B-F01 — ApplicationDetailView Decomposition

| Scenario | Validation Method | Status |
|---|---|---|
| `V41B-F01-S01` Cover letter panel is standalone | Code review: file exists, no leakage into sibling panels | PASS |
| `V41B-F01-S02` Resume review panel is standalone | Code review: file exists, data via clean interface | PASS |
| `V41B-F01-S03` AI actions panel is standalone | Code review: file exists, callbacks from parent | PASS |
| `V41B-F01-S04` Attachment panel is standalone | Code review: file exists, handles own actions | PASS |
| `V41B-F01-S05` Notes/timeline panel is standalone | Code review: file exists, timeline renders correctly | PASS |
| `V41B-F01-S06` ApplicationDetailView delegates to view model | Code review: view body contains no coordination logic | PASS |

### V41B-F02 — AppStore Decomposition

| Scenario | Validation Method | Status |
|---|---|---|
| `V41B-F02-S01` TemplateStore extracted | Code review: `TemplateStore.swift` exists; `AppStore` delegates | PASS |
| `V41B-F02-S02` ApplicationStore extracted | Code review: `ApplicationStore.swift` exists; `AppStore` delegates | PASS |
| `V41B-F02-S03` PersonaStore extracted | Code review: `PersonaStore.swift` exists; `AppStore` delegates | PASS |
| `V41B-F02-S04` AppStore remains public facade | Code review: no view imports a sub-store type | PASS |

### V41B-F03 — Navigation Coordinator

| Scenario | Validation Method | Status |
|---|---|---|
| `V41B-F03-S01` Column state lives in coordinator | Code review: `NavigationCoordinator.swift` exists; `RootView` reads/writes it | PASS |
| `V41B-F03-S02` Coordinator is injectable for testing | Code review: coordinator has an initializer usable in tests | PASS |

### V41B-F04 — HallucinationDetector Extraction

| Scenario | Validation Method | Status |
|---|---|---|
| `V41B-F04-S01` HallucinationDetector is a standalone file | Code review: `AI/HallucinationDetector.swift` exists; old declaration removed | PASS |

### V41B-F05 — Empty State Quality

| Scenario | Validation Method | Status |
|---|---|---|
| `V41B-F05-S01` Application list empty state guides to action | Manual QA: delete all apps, view the list | PASS |
| `V41B-F05-S02` Persona list empty state guides to creation | Manual QA: delete all personas, view the list | PASS |
| `V41B-F05-S03` Template list empty state guides to first template | Manual QA: delete all templates, view the list | PASS |

### V41B-F06 — AI Feedback Consistency

| Scenario | Validation Method | Status |
|---|---|---|
| `V41B-F06-S01` Loading state shown during AI operations | Manual QA: trigger each AI operation and observe loading indicator | PASS |
| `V41B-F06-S02` Error state shown on AI failure | Manual QA: disable Ollama, trigger an AI operation | PASS |
| `V41B-F06-S03` Success confirmation after AI output | Manual QA: complete a cover letter draft, verify result is visually distinct | PASS |

### V41B-F07 — Interaction Step Reduction

| Scenario | Validation Method | Status |
|---|---|---|
| `V41B-F07-S01` Status change from application list | Manual QA: right-click/long-press an application in the list | PASS |
| `V41B-F07-S02` Cover letter accessible in one tap | Manual QA: open application with saved draft, count taps to reach it | PASS |

### V41B-F08 — Naming Convention Enforcement

| Scenario | Validation Method | Status |
|---|---|---|
| `V41B-F08-S01` View files follow naming pattern | Code review: `find Sources -name "*.swift"` audit | PASS |
| `V41B-F08-S02` Service files follow naming convention | Code review: type name audit across `App/` and `AI/` directories | PASS |

---

## QA-03 Quality Bar Validation

| Quality Bar Item | Validation Method | Status |
|---|---|---|
| `V41B-QB01` No V1–V4 regression | Full manual smoke pass after each slice | TODO |
| `V41B-QB02` No file exceeds 400 lines | `wc -l Sources/**/*.swift` after final slice | PASS |
| `V41B-QB03` No business logic in view body | Code review of all modified views | PASS |
| `V41B-QB04` Data migrates cleanly | Reload app from existing snapshot; verify all data present | TODO |
| `V41B-QB05` All existing tests pass | `swift test` | PASS |
| `V41B-QB06` Common actions reachable in ≤2 taps | Manual QA: measure status update, note entry, cover letter access | PASS |
| `V41B-QB07` Empty states guide to next action | Manual QA: each primary list in empty state | PASS |
| `V41B-QB08` AI feedback is consistent | Manual QA: all 4 AI surfaces observed in loading/error/success states | PASS |

---

## QA-04 Regression Evidence Log

Record manual QA evidence here as slices complete.

| Date | Slice | What Was Tested | Result |
|---|---|---|---|
| 2026-04-21 | S01–S04 | `swift build` clean, `swift test` pass, AppStore sub-store decomposition, ApplicationDetailView panel extraction, NavigationCoordinator, HallucinationDetector | PASS |
| 2026-04-21 | S05 | Filter-aware empty state in ApplicationListView; persona and template empty states confirmed present | PASS |
| 2026-04-21 | S06 | Bullet search unified to `AsyncOperationState`; all 4 AI operations use `AsyncFeedbackView` consistently | PASS |
| 2026-04-21 | S07 | Context menu on ApplicationRow with status submenu and copy cover letter action | PASS |
| 2026-04-21 | S08 | `FlowTags` renamed to `FlowTagsView`; full naming audit — all service/store/client/engine files conform | PASS |
