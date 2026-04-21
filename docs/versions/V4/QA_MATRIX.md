# RoleForge V4 QA Matrix

> See [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V4/BDD.md) for the source behavior contract, [IMPLEMENTATION_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V4/IMPLEMENTATION_PLAN.md) for implementation slices, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for ID rules.

## Purpose

This document maps V4 behavior IDs to validation strategy.

It answers:

- what must be tested before V4 ships
- which items should be automated
- which items require manual QA
- what evidence is needed to mark a behavior as validated

## Status Legend

- `Not Started`
- `Planned`
- `In Progress`
- `Covered`
- `Blocked`

## Validation Types

- `Auto` for deterministic automated coverage
- `Manual` for hands-on QA
- `Hybrid` for both

## QA-01 P0 Launch Matrix

| Behavior ID | Behavior | Priority | Validation Type | Current Status | Evidence Needed |
| --- | --- | --- | --- | --- | --- |
| `V4B-F01` | Fit Scoring | P0 | Hybrid | In Progress | Auto: 15 tests in `FitScoringTests.swift` cover all scoring paths, confidence, attribution, and edge cases. Manual: score display and explanation in live app still needs QA pass. |
| `V4B-F02` | Opportunity Prioritization | P0 | Hybrid | In Progress | Auto: 2 sort-logic tests in `FitScoringTests.swift`. Manual: queue layout, color-coded badges, and direct action into application detail still need live app QA pass. |
| `V4B-F03` | Gap Detection | P0 | Hybrid | In Progress | Auto: 7 tests in `FitScoringTests.swift` cover gap classification, evidence attribution, suggestion text, and FitScore/GapReport consistency. Manual: gap display in live app still needs QA pass. |
| `V4B-F04` | Recommendation Surfaces | P1 | Hybrid | Not Started | Deterministic recommendation generation tests; manual QA confirming dashboard cards, dismiss behavior, and reason transparency |
| `V4B-F05` | Navigation Simplification | P0 | Manual | Not Started | Step-count audit for five common tasks before/after; manual QA confirming context preservation on back navigation |
| `V4B-F06` | Workflow Streamlining | P0 | Hybrid | Not Started | Automated check for defaults persistence; manual QA confirming step indicators, default retention, and confirmation dialogs |
| `V4B-F07` | Information Hierarchy | P0 | Manual | Not Started | Manual QA confirming key fields are above the fold in application detail; visual review of list differentiation by state |
| `V4B-F08` | Contextual Empty States | P0 | Manual | Not Started | Manual QA pass over all empty states confirming specific copy and CTA accuracy |
| `V4B-F11` | Quick Jump / Command Palette | P0 | Hybrid | Not Started | Deterministic filter logic tests for palette results; manual QA confirming ⌘K opens overlay, navigation results work, actions fire, Escape dismisses cleanly |
| `V4B-F12` | Keyboard Shortcuts | P0 | Manual | Not Started | Manual QA confirming all defined shortcuts work, appear in menus, and have no conflicts with macOS system bindings |
| `V4B-F13` | Inline Status and Notes Editing | P0 | Hybrid | Not Started | Deterministic test for note append (no overwrite); manual QA confirming inline edits persist, undo works, no navigation required |
| `V4B-F14` | Consistent Async Feedback | P0 | Hybrid | Not Started | Logic tests for `AsyncOperationState` transitions; manual QA visual consistency pass across all async surfaces |
| `V4B-F15` | Tooltips and Contextual Explanations | P0 | Manual | Not Started | Manual QA pass confirming tooltips appear on intelligence surfaces and are absent from self-explanatory controls |

## QA-02 P1 Matrix

| Behavior ID | Behavior | Priority | Validation Type | Current Status | Evidence Needed |
| --- | --- | --- | --- | --- | --- |
| `V4B-F09` | Fit Score History | P1 | Hybrid | Not Started | Persistence test for score history; manual QA confirming history display |
| `V4B-F10` | Priority Queue Filters | P1 | Hybrid | Not Started | Deterministic filter logic tests; manual QA confirming filter UI and session persistence |

## QA-03 Detailed Coverage Priorities

### QA-03-A Highest-value automated coverage

- `QA-03-A01` fit score computation against known persona+job fixture pairs
  Refs: `V4B-F01-S01`, `V4B-F01-S03`
  Status: Covered — `fitScoreAllKeywordsMatchedScoresOne`, `fitScoreAllKeywordsUnmatchedScoresZero`, `fitScoreMixedMatchesComputeCorrectly`, `fitScorePartialMatchCountsAsHalfPoint`

- `QA-03-A02` fit score degrades gracefully with sparse evidence
  Refs: `V4B-F01-S03`
  Status: Covered — `fitScoreWithNoPersonaEvidenceIsLowConfidenceZero`, `fitScoreWithEmptyJobKeywordsIsLowConfidenceZero`, `fitScoreConfidenceIsLowWhenNoEvidence`

- `QA-03-A03` gap detection classifies matched/partial/unmatched correctly for fixture data
  Refs: `V4B-F03-S01`, `V4B-F03-S02`
  Status: Covered — `gapReportMatchedKeywordsHaveEvidenceRefs`, `gapReportUnmatchedKeywordsAppearAsGaps`, `gapReportPartialMatchesAreInPartialBucketAndGaps`

- `QA-03-A04` gap detection runs offline without error
  Refs: `V4B-F03-S04`
  Status: Covered — `FitScoringEngine` is fully synchronous and local; `gapReportEmptyWhenNoKeywords` confirms clean empty-input handling

- `QA-03-A05` opportunity queue sort order is deterministic and correct
  Refs: `V4B-F02-S01`
  Status: Covered — `queueSortByFitScorePlacesHigherScoreFirst`, `queueApplicationWithNoKeywordsScoresZero`

- `QA-03-A06` recommendation generation logic produces correct reason enum for fixture inputs
  Refs: `V4B-F04-S01`, `V4B-F04-S03`
  Status: Not started

- `QA-03-A07` workflow defaults persist correctly across workflow restarts
  Refs: `V4B-F06-S01`
  Status: Not started

- `QA-03-A08` command palette filters results correctly for partial name matches
  Refs: `V4B-F11-S02`
  Status: Not started

- `QA-03-A09` inline note append does not overwrite existing notes
  Refs: `V4B-F13-S02`
  Status: Not started

- `QA-03-A10` `AsyncOperationState` transitions are correct: idle → running → succeeded/failed
  Refs: `V4B-F14-S01`, `V4B-F14-S02`
  Status: Not started

### QA-03-B Manual QA priorities

- `QA-03-B01` fit score and explanation are displayed clearly in application detail
  Refs: `V4B-F01-S01`, `V4B-F01-S04`
  Status: In Progress — `FitAnalysisSection` wired into `ApplicationDetailView`; live app manual QA still needed

- `QA-03-B02` opportunity queue visual distinction is clear between high-priority and passive items
  Refs: `V4B-F02-S02`
  Status: Not started

- `QA-03-B03` navigation step count reduced for: import a job, start a draft, switch persona, view a fit score, add a bullet
  Refs: `V4B-F05-S01`
  Status: Not started

- `QA-03-B04` list scroll and selection state preserved on back navigation
  Refs: `V4B-F05-S02`
  Status: Not started

- `QA-03-B05` application detail key fields visible above the fold on default window size
  Refs: `V4B-F07-S01`
  Status: Not started

- `QA-03-B06` all empty states show specific copy and one concrete CTA
  Refs: `V4B-F08-S01`, `V4B-F08-S02`
  Status: Not started

- `QA-03-B07` all V1 data remains accessible and usable after V4 navigation restructuring
  Refs: `V4B-QB03`
  Status: Not started

- `QA-03-B08` destructive action confirmations are consistent and clearly explain what will be lost
  Refs: `V4B-F06-S03`
  Status: Not started

- `QA-03-B09` ⌘K opens command palette from every main view; Escape closes without side effects
  Refs: `V4B-F11-S01`, `V4B-F11-S04`
  Status: Not started

- `QA-03-B10` all defined keyboard shortcuts appear in app menus and have no macOS system conflicts
  Refs: `V4B-F12-S02`, `V4B-F12-S03`
  Status: Not started

- `QA-03-B11` inline status change and quick note are reachable from list and queue views without detail navigation
  Refs: `V4B-F13-S01`, `V4B-F13-S02`
  Status: Not started

- `QA-03-B12` async feedback visual treatment is identical across fit scoring, gap detection, AI draft, and import
  Refs: `V4B-F14-S03`
  Status: Not started

- `QA-03-B13` tooltips appear on fit score and gap categories; no tooltip on standard nav controls or labeled buttons
  Refs: `V4B-F15-S01`, `V4B-F15-S02`, `V4B-F15-S04`
  Status: Not started

### QA-03-C Regression coverage

- `QA-03-C01` V1 snapshot persistence round-trip still passes after any model changes
  Status: Not started

- `QA-03-C02` V1 import flows (Greenhouse, Indeed, LinkedIn) unaffected by navigation restructuring
  Status: Not started

- `QA-03-C03` cover letter drafting and export unaffected by information hierarchy changes
  Status: Not started

## QA-04 Quality Bar Checklist

| Quality Bar ID | Description | Status |
| --- | --- | --- |
| `V4B-QB01` | Fit scores reflect only grounded evidence | In Progress — engine uses only persona.keywords and bullets; no external signals |
| `V4B-QB02` | Gap detection traceable to real requirements | In Progress — every gap traces to a specific job keyword from extractedKeywords |
| `V4B-QB03` | V1 data intact and accessible post-UX changes | Not Started |
| `V4B-QB04` | Intelligence features degrade gracefully with sparse data | In Progress — confidence.low path, empty states, and zero-keyword guard all tested |
| `V4B-QB05` | Navigation changes do not hide existing functionality | Not Started |
| `V4B-QB06` | Product remains usable offline | In Progress — FitScoringEngine is fully local and synchronous |
| `V4B-QB07` | Scoring and recommendation surfaces are dismissable | Not Started |
