# RoleForge V4.1 Completion Plan

> See [PROJECT_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/PROJECT_PLAN.md) for current priorities, [IMPLEMENTATION_PLAN.md](./IMPLEMENTATION_PLAN.md) for implementation slices, [QA_MATRIX.md](./QA_MATRIX.md) for validation coverage, and [RELEASE_CHECKLIST.md](./RELEASE_CHECKLIST.md) for final release gating.

## Purpose

This document explains how to use the V4.1 doc system to get RoleForge V4.1 shipped.

It is the operating loop, not a strategy document.

---

## CP-01 Core Execution Loop

For every V4.1 slice:

1. Pick the next slice from `IMPLEMENTATION_PLAN.md` (follow the dependency order)
2. Confirm no prior slice introduced a regression (`swift build` + spot check)
3. Implement the slice against its `V41B-*` behavior IDs
4. Update `QA_MATRIX.md` with validation status for affected behaviors
5. Add an entry to the QA-04 regression evidence log
6. Close the slice only when the release checklist gate it contributes to is passable

---

## CP-02 Phase Plan

### CP-02-A Phase 1: Structural Foundation (Slices S01–S03)

Goal:

Extract isolated types before touching the largest files. These are the lowest-risk moves and unlock the later high-value decompositions.

Slices:

- `V41I-S01` — `HallucinationDetector` extraction
- `V41I-S02` — `AppStore` sub-store extraction
- `V41I-S03` — `NavigationCoordinator` extraction

Definition of complete:

- Each extracted type lives in its own file
- `swift build` clean
- Existing tests pass

### CP-02-B Phase 2: ApplicationDetailView Decomposition (Slice S04)

Goal:

Break the largest file in the codebase (1074 lines) into focused panels and a view model. This is the highest-risk slice and must be done deliberately.

Slices:

- `V41I-S04` — ApplicationDetailView panel decomposition

Recommended sub-order within S04:

1. Create the view model first — gives panels a place to read and write state
2. Extract panels starting from least-coupled (notes/timeline) to most-coupled (cover letter)
3. Verify the full application detail flow manually after each panel extraction

Definition of complete:

- `ApplicationDetailView.swift` is under 150 lines
- All panels are standalone files
- Manual QA confirms all application detail behaviors work

### CP-02-C Phase 3: UX Polish (Slices S05–S07)

Goal:

Improve the user-facing experience through empty states, AI feedback consistency, and step reduction. These can run in parallel after S04 is complete.

Slices:

- `V41I-S05` — Empty state quality
- `V41I-S06` — AI feedback consistency
- `V41I-S07` — Interaction step reduction

Definition of complete:

- All three primary list views have actionable empty states
- All AI surfaces show consistent loading/error/success states
- Status change and cover letter access are each reachable in ≤2 taps

### CP-02-D Phase 4: Naming Enforcement (Slice S08)

Goal:

Lock in consistent naming conventions across the refactored codebase. Do this last to avoid renaming targets mid-refactor.

Slices:

- `V41I-S08` — Naming convention enforcement

Definition of complete:

- All view files follow naming convention
- All store/engine/client types follow naming convention
- `swift build` clean

---

## CP-03 Operating Cadence

### CP-03-A Start of a slice

- Read the slice definition in `IMPLEMENTATION_PLAN.md`
- Run `swift build` to confirm a clean baseline
- Note the `V41B-*` IDs the slice implements — these drive QA validation

### CP-03-B During implementation

- Reference `V41B-*` IDs in commit notes or PR descriptions if using version control
- Run `swift build` after each meaningful sub-step (don't batch until it stops building)
- Prioritize structural correctness over code style — naming cleanup is Slice S08

### CP-03-C After each slice

- Update `QA_MATRIX.md` status for all affected behaviors
- Add a row to the QA-04 regression evidence log
- Run the release checklist gate checks that the slice contributes to
- Update slice status in `IMPLEMENTATION_PLAN.md` from `TODO` to `DONE`

---

## CP-04 Done Rules

A slice is done only when:

- the implementation satisfies its `V41B-*` behavior IDs
- the QA matrix has a validation path and evidence recorded
- the change does not introduce a regression from V1–V4 behavior
- `swift build` is clean

---

## CP-05 Recommended Execution Sequence

1. Extract `HallucinationDetector` (30 min)
   Ref: `V41I-S01`

2. Extract `AppStore` sub-stores (2–3 hours)
   Ref: `V41I-S02`

3. Extract `NavigationCoordinator` (1–2 hours)
   Ref: `V41I-S03`

4. Decompose `ApplicationDetailView` into panels + view model (4–6 hours, do in one focused session)
   Ref: `V41I-S04`

5. Add empty states, fix AI feedback, reduce interaction steps (1–2 hours total)
   Refs: `V41I-S05`, `V41I-S06`, `V41I-S07`

6. Naming convention pass (1 hour)
   Ref: `V41I-S08`

7. Close the release checklist
   Ref: all `RC-*` items
