# RoleForge V3 QA Matrix - Persona Engine

> See [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V3/BDD.md) for the source behavior contract, [IMPLEMENTATION_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V3/IMPLEMENTATION_PLAN.md) for technical slices, and [RELEASE_CHECKLIST.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V3/RELEASE_CHECKLIST.md) for final release gates.

## QA-01 Behavior Validation Mapping

| Behavior ID | Behavior | Priority | Validation Type | Current Status | Evidence Needed |
| --- | --- | --- | --- | --- | --- |
| `V3B-F01-S01` | Personas store Value Prop and Core Narrative | P0 | Hybrid | Implemented | `PersonaDetailView` Lane Positioning section; `snapshotRoundTripPreservesV3PersonaPositioningFields` passes |
| `V3B-F01-S02` | Target Seniority used in fit analysis | P0 | Auto | Existing | `targetSeniority` already on `Persona` struct; needs AI prompt snapshot test |
| `V3B-F01-S03` | One-time positioning nudge for existing personas | P0 | Manual | Implemented | Nudge banner in `PersonaDetailView`; `personaV3FieldsDecodeGracefullyFromPreV3Snapshot` verifies `hasSeenPositioningNudge` defaults false; needs manual QA pass |
| `V3B-F02-S01` | Templates can be scoped to a persona | P0 | Hybrid | Implemented | `TemplateDetailView` persona picker; `templatesForApplicationReturnsUnscopedAndMatchingPersonaTemplates` passes; `ApplicationDetailView` template picker filtered via `AppStore.templatesForApplication(personaID:)` |
| `V3B-F02-S02` | Evidence bank filtering by persona | P0 | Manual | Existing | Application workflow already scopes bullet search to the selected persona; manual QA pending |
| `V3B-F02-S03` | Scoped templates don't break existing apps | P0 | Auto | Implemented | `scopingTemplateToADifferentPersonaDoesNotMutateExistingApplicationRecord` passes |
| `V3B-F03-S01` | Lane switching filters application list | P0 | Hybrid | Implemented | `laneFilterShowsOnlyApplicationsForActiveLane` passes; manual QA pending |
| `V3B-F03-S02` | New application inherits active persona | P0 | Auto | Implemented | `newApplicationInheritsActiveLanePersonaID` passes; `newApplicationWithNoActiveLaneFallsBackToSelectedPersona` passes |
| `V3B-F03-S03` | Show All Lanes toggle always accessible | P0 | Manual | Implemented | "Show All Lanes" button rendered in `ApplicationListView` header when lane active; manual QA pending |
| `V3B-F03-S04` | Active lane indicator visible when filtering | P0 | Manual | Implemented | Lane name + "lane" label rendered in banner when `activeLanePersonaID` set; manual QA pending |
| `V3B-F04-S01` | Persona tone/emphasis in AI prompts | P0 | Auto | Implemented | `personaValuePropAndToneReachCoverLetterDraftRequest` passes; `OllamaAIClient` injects into system prompt when non-empty |
| `V3B-F04-S02` | Value Prop visible in draft context summary | P0 | Manual | Implemented | `DraftContextSummaryView` shows Value Proposition section when non-empty; manual QA pending |
| `V3B-F05-S01` | Lane gap analysis in bullet bank | P1 | Hybrid | Implemented | `keywordGapAnalyzerIdentifiesCoveredAndMissingKeywords` and `keywordGapAnalyzerReturnsAllMissingWhenBulletsAreEmpty` pass; `KeywordGapView` renders in `PersonaDetailView` when keywords are present; manual QA pending |

## QA-02 Detailed Coverage Priorities

### QA-02-A Highest-value automated coverage
- `QA-02-A01` **Migration test**: existing `Persona` snapshots decode without errors after V3 struct changes — all new fields (valueProposition, coreNarrative, tonePreferences, targetSeniority) use empty string or nil defaults
- `QA-02-A02` **Lane filter**: ✅ `laneFilterShowsOnlyApplicationsForActiveLane` passes
- `QA-02-A03` **New application default**: ✅ `newApplicationInheritsActiveLanePersonaID` and `newApplicationWithNoActiveLaneFallsBackToSelectedPersona` pass
- `QA-02-A04` **Template scoping**: ✅ `templatesForApplicationReturnsUnscopedAndMatchingPersonaTemplates` passes
- `QA-02-A05` **Template backward compatibility**: ✅ `scopingTemplateToADifferentPersonaDoesNotMutateExistingApplicationRecord` passes
- `QA-02-A06` **AI prompt snapshot**: ✅ `personaValuePropAndToneReachCoverLetterDraftRequest` passes

### QA-02-B Highest-value manual QA passes
- `QA-02-B01` Switch persona in sidebar — verify application list shows only that lane's applications — then activate Show All Lanes — verify all applications return and the toggle state is clear
- `QA-02-B02` Create a new application while a lane is active — verify it defaults to that persona without the user choosing it
- `QA-02-B03` Open an existing persona with no Value Prop — verify one-time nudge appears — fill in the fields — verify the nudge does not reappear on next open
- `QA-02-B04` Draft a cover letter for two personas with different Value Props and tones — verify the drafts read distinctly differently
- `QA-02-B05` Scope a template to Persona A — switch to Persona B in an application — verify the scoped template does not appear — switch back to Persona A — verify it reappears

### QA-02-C Quality Bar Checks
- `QA-02-C01` Switch lanes 5+ times rapidly — no application data is lost or corrupted
- `QA-02-C02` Open a persona created before V3 — app does not crash, all prior functionality works
- `QA-02-C03` Show All Lanes toggle works from any sidebar selection, including when no lane is explicitly active
- `QA-02-C04` Scoping a template does not alter any existing `ApplicationRecord` that previously applied it

## QA-03 Exit Rule

V3 is QA-complete only when:
- All P0 behaviors have a passed validation entry in QA-01
- Migration smoke test passes against a snapshot created before V3 fields were added
- Manual QA evidence is recorded for lane switching, Show All Lanes toggle, and active lane indicator
- AI prompt snapshot tests confirm persona positioning (Value Prop, tone) reaches the model

## QA-04 Manual QA Session Log

### QA-04-2026-04-20-A
Date: `2026-04-20`
Tester: RoleForge Agent
Scope: Pre-development audit
Result: V3 operating docs being populated. Implementation not yet started. QA matrix established for execution readiness.
