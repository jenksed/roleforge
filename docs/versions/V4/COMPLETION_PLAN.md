# RoleForge V4 Completion Plan

> See [PROJECT_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/PROJECT_PLAN.md) for current priorities, [IMPLEMENTATION_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V4/IMPLEMENTATION_PLAN.md) for implementation slices, [QA_MATRIX.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V4/QA_MATRIX.md) for validation coverage, and [RELEASE_CHECKLIST.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V4/RELEASE_CHECKLIST.md) for final release gating.

## Purpose

This document explains how to use the V4 doc system to get RoleForge to a real V4 ship.

It is the operating loop, not another strategy document.

## CP-01 Core Execution Loop

For every V4 work item:

1. choose the next behavior IDs from `docs/versions/V4/BDD.md`
2. confirm the item is prioritized and sequenced in `docs/versions/V4/IMPLEMENTATION_PLAN.md`
3. implement against the matching slice
4. update validation status in `docs/versions/V4/QA_MATRIX.md`
5. close the item only when it can pass the relevant release checklist expectations

## CP-02 Phase Plan

### CP-02-A Phase 1: Intelligence Foundation

Goal:

Build the fit scoring and gap detection engines that all intelligence features depend on.

Primary refs:
- `V4B-F01`
- `V4B-F03`

Definition of complete:

- `FitScore` model exists with grounded computation
- `GapReport` model classifies requirements correctly
- both are covered by deterministic tests against fixture data
- both degrade gracefully with sparse evidence

### CP-02-B Phase 2: Opportunity Queue and Recommendations

Goal:

Surface intelligence to users in actionable list and dashboard views.

Primary refs:
- `V4B-F02`
- `V4B-F04`

Definition of complete:

- opportunity queue is navigable and sortable by fit score
- high-priority items are visually distinct
- dashboard recommendations are dismissable and transparent about reason

### CP-02-C Phase 3: UX Simplification

Goal:

Restructure navigation and information hierarchy to reduce friction and support the new intelligence surfaces.

Primary refs:
- `V4B-F05`
- `V4B-F06`
- `V4B-F07`
- `V4B-F08`

Definition of complete:

- common tasks require fewer steps
- application detail shows key fields above the fold
- workflow defaults are retained across sessions
- all empty states are specific and actionable

### CP-02-D Phase 4: Launch Hardening

Goal:

Close the final gaps against the release gate and confirm V1 regression passes.

Primary refs:
- `V4B-QB01` through `V4B-QB07`
- `QA-03-C01` through `QA-03-C03` (V1 regression)

Definition of complete:

- QA matrix P0 items all have evidence
- V1 regression suite passes
- release checklist is passable without hand-waving

## CP-03 Weekly Operating Cadence

### CP-03-A Start of week

- pick the next implementation slice from `docs/versions/V4/IMPLEMENTATION_PLAN.md`
- confirm which behavior IDs are being targeted
- check whether any V1-V3 foundations are affected and note them

### CP-03-B During implementation

- reference `V4B-*` IDs in notes and PR descriptions
- update `README.md` and `PROJECT_PLAN.md` when current state changes materially
- run V1 regression tests before merging any view or model changes

### CP-03-C End of week

- update `docs/versions/V4/QA_MATRIX.md` statuses
- record what moved from Not Started to Covered
- check whether any release checklist items are ready to mark off

## CP-04 Done Rules

A work item should only be considered done when:

- the implementation satisfies the intended `V4B-*` behavior IDs
- the QA matrix has a validation path and evidence
- the change does not violate the quality bar
- V1 regression tests still pass
- the docs reflect the new status accurately

## CP-05 Recommended Next Sequence

1. ~~build `FitScore` model and scoring engine~~ **Done** (2026-04-20)
   Refs: `V4B-F01`
2. ~~build `GapReport` model and gap detection~~ **Done** (2026-04-20)
   Refs: `V4B-F03`
3. build opportunity queue view
   Refs: `V4B-F02`
4. restructure information hierarchy in application detail
   Refs: `V4B-F07`
5. simplify navigation structure
   Refs: `V4B-F05`
6. update empty states
   Refs: `V4B-F08`
7. streamline repeated workflow steps
   Refs: `V4B-F06`
8. add recommendation surfaces to dashboard
   Refs: `V4B-F04`
9. close P0 QA gaps and run V1 regression
10. evaluate and ship P1 items if time allows
    Refs: `V4B-F09`, `V4B-F10`

## CP-06 Completion Status Report (2026-04-20)

### CP-06-A Phase 1: Intelligence Foundation (Completed)

- **Work**: Built `FitScore` and `GapReport` models with `FitScoringEngine` — local, synchronous, deterministic. No AI client or network required. `FitAnalysisSection` wired into `ApplicationDetailView` after Signals. `FlowTags` promoted to shared component.
- **Evidence**: 22 deterministic tests in `FitScoringTests.swift`. Release build clean. App running.

### CP-06-B Phase 2: Opportunity Queue and Recommendations (Next)

- **Status**: Not started. `V4I-03-B` (queue view) is the next target.
