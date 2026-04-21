# RoleForge V3 Completion Plan - Persona Engine

> See [PROJECT_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/PROJECT_PLAN.md) for current priorities, [IMPLEMENTATION_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V3/IMPLEMENTATION_PLAN.md) for slices, [QA_MATRIX.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V3/QA_MATRIX.md) for validation, and [RELEASE_CHECKLIST.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V3/RELEASE_CHECKLIST.md) for the ship gate.

## Purpose

This document explains the execution loop for V3 "Persona Engine."

V3 goal: Make personas a genuine multi-lane operating context — not just profile containers.

It is the operating loop, not another strategy document.

## CP-01 Core Execution Loop

For every V3 work item:
1. Choose behavior IDs from `docs/versions/V3/BDD.md`.
2. Implement against the slice in `docs/versions/V3/IMPLEMENTATION_PLAN.md`.
3. Update status in `docs/versions/V3/QA_MATRIX.md`.
4. Close only when it satisfies the relevant `RELEASE_CHECKLIST.md` expectations.

## CP-02 Completion Phases

### CP-02-A Phase 1: Persona Model & Migration

Goal:
Enrich the Persona struct with V3 positioning fields without breaking any existing data.

Key refs:
- `V3B-F01-S01`, `V3B-F01-S02`, `V3B-F01-S03`
- `V3B-R07`, `V3B-QB01`, `V3B-QB02`

Definition of done:
- New fields (`valueProposition`, `coreNarrative`, `tonePreferences`, `targetSeniority`) added to `Persona` struct with safe defaults
- `AppPersistence` migration handles existing snapshots without data loss
- `PersonaDetailView` exposes the new positioning fields
- Migration smoke test passes against a pre-V3 snapshot
- One-time nudge surfaces for existing personas with empty positioning fields

### CP-02-B Phase 2: Sidebar Lane Switching & Filter

Goal:
Make persona switching a real mode change — filter the application list, not just reorder it, and give the user a safe escape hatch.

Key refs:
- `V3B-F03-S01`, `V3B-F03-S02`, `V3B-F03-S03`, `V3B-F03-S04`
- `V3B-R05`, `V3B-R06`

Definition of done:
- `AppStore` exposes an active lane filter; filtered application list computes correctly
- Application list shows only active-persona applications when a lane is selected
- "Show All Lanes" toggle is persistently visible in the application list header when filtering is on
- Active lane label or badge is visible in the application list header
- New applications created while a lane is active automatically inherit that persona

### CP-02-C Phase 3: Scoped Resources

Goal:
Templates and the evidence bank respect the active persona context without breaking existing applications.

Key refs:
- `V3B-F02-S01`, `V3B-F02-S02`, `V3B-F02-S03`
- `V3B-QB04`

Definition of done:
- `WorkflowTemplate` has an optional `restrictedPersonaID` field
- `AppStore` filters templates by persona in the application workflow
- Existing applications are not mutated when a template they applied is later scoped to a different persona
- Evidence search in the application workflow prioritizes the active persona's bullets

### CP-02-D Phase 4: Lane-Aware AI Tailoring

Goal:
Persona positioning flows into AI prompts and is visible to the user in the draft context.

Key refs:
- `V3B-F04-S01`, `V3B-F04-S02`
- `V3B-QB05`

Definition of done:
- `AIWorkspace.draftCoverLetter` includes `valueProposition` and `tonePreferences` as system prompt constraints when non-empty
- `DraftContextSummaryView` shows the persona's Value Proposition when it was used
- AI prompt snapshot test confirms positioning reaches the model

### CP-02-E Phase 5: Lane Gap Analysis (P1) & Launch Hardening

Goal:
Surface basic gap feedback for the bullet bank, then close the release checklist.

Key refs:
- `V3B-F05-S01`
- `V3B-DOD01` through `V3B-DOD05`

Definition of done:
- Persona detail view shows a keyword gap report using lexical matching (not AI inference) against the persona's target keywords
- Manual QA evidence recorded for all P0 behaviors
- Release checklist is fully passable without hand-waving

## CP-03 Done Rules

A V3 work item is done when:
- The implementation satisfies the referenced `V3B-*` behavior IDs.
- Migration safety is verified — no existing persona data is altered by the change.
- Lane filter and Show All Lanes behavior passes the relevant manual QA check.
- AI positioning changes are captured in prompt snapshot tests.
- QA matrix status is updated with evidence.

## CP-04 Recommended Next Sequence

1. **Model expansion**: Add V3 fields to `Persona` and `WorkflowTemplate`; write migration smoke test against a pre-V3 snapshot.
2. **Sidebar lane filter**: Expose active lane state in `AppStore`; filter application list; add Show All Lanes toggle and active lane indicator to `ApplicationListView`.
3. **Scoped templates**: Add `restrictedPersonaID` to `WorkflowTemplate`; filter in `AppStore`; verify backward compatibility for existing applications.
4. **AI tailoring**: Pass `valueProposition` and `tonePreferences` into `AIWorkspace.draftCoverLetter`; surface Value Prop in `DraftContextSummaryView`.
5. **Lane gap analysis**: Implement keyword gap heuristics on `PersonaDetailView` using the existing `lexicalOverlapScore` logic already in `AIWorkspace`.
6. **QA and hardening**: Run manual QA sessions against all P0 behaviors, record evidence in the QA matrix, run release checklist.
