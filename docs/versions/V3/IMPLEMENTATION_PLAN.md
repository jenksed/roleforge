# V3 Implementation Plan - Persona Engine

> See [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V3/BDD.md) for the behavior contract, [PROJECT_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/PROJECT_PLAN.md) for execution priorities, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for ID usage.

## V3I-01 Purpose

This document translates the V3 "Persona Engine" behavior contract into implementation slices.

V3 focus: Multi-lane professional identity, resource scoping, and context-aware tailoring.

## V3I-02 Foundation Slices

### V3I-02-A Enhanced Persona Model

Status:
Complete

Refs:
`V3B-F01-S01`, `V3B-F01-S02`

Implementation:
- update `Persona` struct to include `valueProposition`, `coreNarrative`, and `tonePreferences`
- extend migration logic in `AppPersistence` to handle default values for new persona fields
- enhance `PersonaDetailView` with new positioning and narrative fields

### V3I-02-B Scoped Resource Logic

Status:
Complete

Refs:
`V3B-F02-S01`, `V3B-F02-S02`

Implementation:
- update `WorkflowTemplate` to include an optional `restrictedPersonaID`
- modify `AppStore` filtering to scope templates based on the current selection or application context
- enhance `TemplatesView` and `ApplicationDetailView` to handle scoped filtering

### V3I-02-C Sidebar Lane Switching & UI Context

Status:
Complete

Refs:
`V3B-F03-S01`, `V3B-F03-S02`, `V3B-F03-S03`, `V3B-F03-S04`

Implementation:
- expose `activeLanePersonaID: UUID?` on `AppStore`; derive a filtered application list from it
- add an active lane selector (persona picker) to the sidebar
- add a "Show All Lanes" toggle and active lane label to `ApplicationListView` header — visible whenever `activeLanePersonaID` is set
- update the application creation flow to inherit the active persona from the current lane
- adjust `DashboardView` to reflect only active lane metrics when a lane is selected

### V3I-02-E Migration & Onboarding for Existing Personas

Status:
Complete

Refs:
`V3B-F01-S03`, `V3B-R07`, `V3B-QB02`

Implementation:
- add `valueProposition`, `coreNarrative`, `tonePreferences`, `targetSeniority` to `Persona` with `decodeIfPresent` defaulting to `""` or `nil`
- write a migration smoke test: encode a pre-V3 `Persona` snapshot (without new fields), decode it, assert no crash and all prior fields are intact
- add a one-time dismissal flag (e.g., `hasSeenPositioningNudge: Bool`) to `Persona`, defaulting to `false` for existing personas
- show a nudge banner in `PersonaDetailView` when all positioning fields are empty and `hasSeenPositioningNudge` is false
- set `hasSeenPositioningNudge = true` when the user dismisses the nudge or fills in any positioning field

### V3I-02-D Lane-Aware AI Tailoring

Status:
Complete

Refs:
`V3B-F04-S01`, `V3B-SCP03`

Implementation:
- modify `AIWorkspace` prompt building to include `valueProposition` and `tonePreferences` as system constraints
- implement `Lane Gap Analysis` heuristics based on keyword targets versus bullet bank content — `KeywordGapAnalyzer` with `KeywordGapView` in `PersonaDetailView`; complete

## V3I-03 Build Sequence

1. `V3I-03-01` **Model Expansion & Migration**: Add V3 persona fields with safe defaults; write migration smoke test; add one-time positioning nudge. Refs: `V3I-02-A`, `V3I-02-E`.
2. `V3I-03-02` **Sidebar Lane Switching**: Expose active lane in AppStore; filter application list; add Show All Lanes toggle and active lane indicator. Refs: `V3I-02-C`.
3. `V3I-03-03` **Scoped Resource Filtering**: Add `restrictedPersonaID` to templates; filter in AppStore; protect existing applications. Refs: `V3I-02-B`.
4. `V3I-03-04` **Lane-Aware Prompting**: Integrate persona positioning into AI drafting; surface Value Prop in draft context summary. Refs: `V3I-02-D`.
5. `V3I-03-05` **Lane Gap Analysis**: Basic keyword gap heuristics on persona detail view using existing lexical scoring. Refs: `V3I-02-D`.

## V3I-04 Test Priorities

### V3I-04-A Automated Verification
- unit tests for migration with new persona fields
- filtering logic tests for scoped templates
- AI prompt snapshot tests: ensure persona-specific constraints are included

### V3I-04-B Manual QA Focus
- sidebar switching responsiveness and list-filtering quality
- "New Application" default inheritance from the active lane
- Qualitative check: do drafts feel distinctly different across two personas?

## V3I-05 Success Criteria
- a user can switch between an "IC" and "Management" lane and see a completely different set of templates and high-priority bullets
- new applications automatically assign the persona for the currently active lane
- cover letters for different personas use visibly distinct value propositions and tones
