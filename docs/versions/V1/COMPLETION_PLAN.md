# RoleForge V1 Completion Plan

> See [PROJECT_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/PROJECT_PLAN.md) for current priorities, [IMPLEMENTATION_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V1/IMPLEMENTATION_PLAN.md) for implementation slices, [QA_MATRIX.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V1/QA_MATRIX.md) for validation coverage, and [RELEASE_CHECKLIST.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V1/RELEASE_CHECKLIST.md) for final release gating.

## Purpose

This document explains how to use the V1 doc system to get RoleForge to a real V1 ship.

It is the operating loop, not another strategy document.

## CP-01 Core Execution Loop

For every V1 work item:

1. choose the next behavior IDs from `docs/versions/V1/BDD.md`
2. confirm the item is prioritized in `docs/PROJECT_PLAN.md`
3. implement against the matching slice in `docs/versions/V1/IMPLEMENTATION_PLAN.md`
4. update validation status in `docs/versions/V1/QA_MATRIX.md`
5. close the item only when it can pass the relevant release checklist expectations

## CP-02 Phase Plan

### CP-02-A Phase 1: Finish existing foundations

Goal:

Turn partially built systems into ship-ready features.

Primary refs:

- `V1B-F07`
- `V1B-F08`
- `V1B-F16-S02`
- `V1B-F20-S02`

Definition of complete:

- templates no longer feel placeholder
- template application is trustworthy and visible
- template workflow passes the QA matrix expectations

### CP-02-B Phase 2: Ship one trustworthy import path

Goal:

Keep the supported import paths trustworthy before broadening the final provider scope.

Primary refs:

- `V1B-F09-S01`
- `V1B-F10`
- `V1B-F11`
- `V1B-F22-S02`

Definition of complete:

- import from URL is available in the app
- review-before-commit works
- duplicate warning works
- failure falls back cleanly to manual flow

### CP-02-C Phase 3: Add application package durability

Goal:

Finish the local package-management and durability part of the application workflow.

Primary refs:

- `V1B-F18`
- `V1B-F21-S04`
- `V1B-F23-S01`

Definition of complete:

- application attachments exist
- files persist and delete safely
- generated and imported assets stay organized per application

### CP-02-D Phase 4: Close trust and first-run gaps

Goal:

Make the product feel safe, intentional, and understandable.

Primary refs:

- `V1B-F01`
- `V1B-F17`
- `V1B-F20`
- `V1B-F21`
- `V1B-F22`
- `V1B-F24`

Definition of complete:

- empty app feels guided
- backend state is visible
- failures are clear
- destructive actions are safe
- normal workflows feel responsive

### CP-02-E Phase 5: Launch hardening

Goal:

Close the final gaps against the release gate.

Primary refs:

- `V1B-F19-S02`
- `V1B-F31`
- `V1B-QB01` through `V1B-QB08`

Definition of complete:

- timeline metadata is sufficient for responsible tracking
- QA matrix is filled with evidence
- release checklist is passable without hand-waving

## CP-03 Weekly Operating Cadence

### CP-03-A Start of week

- pick one `P0` feature group or tightly related set of scenarios
- record the target IDs in the active task or branch notes
- confirm what is already done versus still missing

### CP-03-B During implementation

- reference `V1B-*` IDs in tickets, notes, and PR descriptions
- update `README.md` and `PROJECT_PLAN.md` if the visible current state changes materially
- preserve completed work in docs instead of flattening everything into “to do”

### CP-03-C End of week

- update `docs/versions/V1/QA_MATRIX.md` statuses
- record what moved from scaffold to complete
- check whether any checklist items are now ready to mark off
- refresh `docs/versions/V1/MANUAL_QA_COMMANDS.md` if the scripted smoke path or launch commands changed materially

## CP-04 Done Rules

A work item should only be considered done when:

- the implementation satisfies the intended `V1B-*` behavior IDs
- the QA matrix has a validation path and evidence
- the change does not violate the quality bar
- the docs reflect the new status accurately

## CP-05 Recommended Next Sequence

1. finish templates completion
   Refs: `V1B-F07`, `V1B-F08`
2. harden the supported import providers and close provider QA
   Refs: `V1B-F09`, `V1B-F10`, `V1B-F11`
3. validate persistence, attachments, and export durability
   Refs: `V1B-F02`, `V1B-F18`, `V1B-F23`
4. gather manual QA evidence for first-run, settings, recovery, and responsiveness
   Refs: `V1B-F01`, `V1B-F17`, `V1B-F20`, `V1B-F21`, `V1B-F22`
5. close timeline metadata and launch-readiness gaps
   Refs: `V1B-F19`, `V1B-F31`

## CP-07 V1 Completion Status Report (2026-04-20)

### CP-07-A Phase 1: Foundations (Completed)
- **Work**: Tightened first-run guidance, solidified template duplication/deletion, and verified non-destructive application logic.
- **Evidence**: `templateDuplicationAndDeletionBehaveSafely`, `templateImpactAssignsPersonaAndAppendsNotesWithoutOverwriting`.

### CP-07-B Phase 2: Core Workflows (Completed)
- **Work**: Verified Greenhouse, Indeed, and LinkedIn parsers via smoke tests. Finalized import review confidence states.
- **Evidence**: `V1SmokeTests.swift`, `JobImportSheet.swift` logic audit.

### CP-07-C Phase 3: Package Durability (Completed)
- **Work**: Verified application attachment persistence, metadata storage, and safe deletion.
- **Evidence**: `applicationAttachmentImportPersistsAcrossReloadAndDeletesStoredFile`.

### CP-07-D Phase 4: Trust and Polish (Completed)
- **Work**: Verified AI backend visibility, timeline metadata capture, and empty-state guidance.
- **Evidence**: `firstRunDashboardV1Smoke`, `DashboardView.swift` audit.

### CP-07-E Phase 5: Launch Hardening (Active)
- **Work**: Final checklist audit and manual QA evidence consolidation.
