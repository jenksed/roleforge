# V4 Implementation Plan

> See [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V4/BDD.md) for the behavior contract, [PROJECT_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/PROJECT_PLAN.md) for current execution priorities, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for ID usage.

## V4I-01 Purpose

This document translates the V4 behavior contract into implementation slices.

It is intentionally status-aware:

- completed V1-V3 foundations should be carried forward, not replaced
- new intelligence work builds on the existing persona and evidence model
- UX work restructures surfaces — it does not rebuild from scratch

## V4I-02 Pre-Conditions

V4 implementation assumes:

- V1 is complete: application workflow, persistence, attachments, templates, and import are all shipped and stable
- V2 is complete: AI outputs are inspectable and grounded with source-linked rationale
- V3 is complete: personas have strong definitions, evidence libraries, and lane-specific positioning

Do not begin V4 execution until the above are true.

## V4I-03 Slice Definitions

### V4I-03-A Fit Scoring Engine

Status:
Completed foundation

Implements:
`V4B-F01-S01`, `V4B-F01-S02`, `V4B-F01-S03`, `V4B-F01-S04`

Completed:
- `FitScore` model: score (0–1), confidence (low/medium/high with label and explanation), matched/partial/unmatched keyword buckets, contributing bullet IDs, scorePercent helper
- `FitScoringEngine.score(jobKeywords:persona:)` — local, synchronous, deterministic; no network required
- Shared `analyze()` internal method used by both `score()` and `gapReport()` to avoid double computation
- `FitAnalysisSection` SwiftUI view: score percent with color coding, confidence badge with `.help()` tooltip, matched/partial/missing chips, wired into ApplicationDetailView after Signals section
- Empty states: "Select a persona" and "Extract keywords" with specific guidance copy
- `FlowTags` extracted from private in ApplicationDetailView to `Components/FlowTags.swift`
- 15 deterministic unit tests in `FitScoringTests.swift` covering all scoring paths, confidence levels, token normalization, bullet attribution, and scorePercent rounding

Evidence:
`FitScoringTests.swift` — fitScoreAllKeywordsMatchedScoresOne, fitScoreWithNoPersonaEvidenceIsLowConfidenceZero, fitScoreBulletContributionIsTracked, fitScoreConfidenceIsHighWithRichEvidence (and 11 others)

### V4I-03-B Opportunity Prioritization Queue

Status:
Completed foundation

Implements:
`V4B-F02-S01`, `V4B-F02-S02`, `V4B-F02-S03`

Completed:
- `OpportunityQueueView`: sortable list of all non-archived applications with inline fit score badge, status badge, company, and last-activity date
- Sort modes: fit score (default, high→low), last activity (recent→oldest), status (by workflow priority)
- Fit score badge is color-coded: green ≥70%, orange 40–69%, red <40%; "—" shown with tooltip if no data
- `AppSection.queue` added to navigation; wired into `ContentColumn` and `DetailColumn` in `RootView` — selecting a queue row opens `ApplicationDetailView` in the detail pane
- Empty state with specific guidance when no applications exist
- 2 deterministic tests for sort-order correctness and zero-score behavior

Evidence:
`FitScoringTests.swift` — queueSortByFitScorePlacesHigherScoreFirst, queueApplicationWithNoKeywordsScoresZero

### V4I-03-C Gap Detection

Status:
Completed foundation

Implements:
`V4B-F03-S01`, `V4B-F03-S02`, `V4B-F03-S03`, `V4B-F03-S04`

Completed:
- `GapReport` model: `KeywordEvidence` (keyword + contributing bullet IDs), `GapItem` (keyword, isPartial, `SuggestedAction` enum with addBullet/refineBullet prompts), matched/partial/gaps collections
- `FitScoringEngine.gapReport(jobKeywords:persona:)` — derived from shared `analyze()`, fully offline
- `GapItemRow` SwiftUI component: icon distinguishes partial (orange minus) from unmatched (red x), shows keyword and actionable suggestion text
- Gap report view inline in `FitAnalysisSection`: Gaps → Partial matches → Matched sections in order of priority
- 7 deterministic unit tests covering evidence attribution, gap classification, suggestion text, partial bucket placement, and FitScore/GapReport consistency

Evidence:
`FitScoringTests.swift` — gapReportMatchedKeywordsHaveEvidenceRefs, gapReportUnmatchedKeywordsAppearAsGaps, gapReportGapItemsHaveAddBulletSuggestion, gapReportPartialMatchesAreInPartialBucketAndGaps, fitScoreAndGapReportAreConsistentForSameInput (and 2 others)

### V4I-03-D Recommendation Surfaces

Status:
Completed foundation

Implements:
`V4B-F04-S01`, `V4B-F04-S02`, `V4B-F04-S03`

Completed:
- `Recommendation` model in `Models/Recommendation.swift`: `reason` enum with `highFitInactive(fitPercent:)`, `staleApplication(daysSinceActivity:)`, `pendingStep(description:)` cases; title, systemImage, explanation derived from reason
- `AppStore.recommendations` computed property: generates cards for high-fit-inactive (≥70% fit, still prospect/drafting), stale (>14 days, not closed/offer), and no-persona-assigned; filtered by dismissed IDs
- `AppStore.dismissedRecommendationIDs: Set<UUID>` session state for dismissals
- `AppStore.dismissRecommendation(_:)` removes card without touching the underlying application
- `RecommendationCard` private component in DashboardView: icon, reason title, application name, explanation text, "View" (navigates) and "Dismiss" (removes) actions
- Cards surfaced on Dashboard above Priority Queue section, up to 5 shown; not shown when recommendations is empty

### V4I-03-E Navigation Simplification

Status:
Completed foundation

Implements:
`V4B-F05-S01`, `V4B-F05-S02`, `V4B-F05-S03`

Completed:
- `SidebarView` restructured into three workflow sections: Work (Dashboard, Queue, Applications), Build (Personas, Templates, Assets), System (Analytics, Settings)
- "Quick Actions" section at bottom of sidebar: New Application first, then New Persona
- Active application count badge on Queue sidebar item
- `activeApplicationCount` parameter wired from RootView with live store count
- `AppSection.queue` added and fully wired into `ContentColumn` (OpportunityQueueView) and `DetailColumn` (ApplicationDetailView with shared selectedApplicationID)

### V4I-03-F Workflow Streamlining

Status:
Completed foundation

Implements:
`V4B-F06-S01`, `V4B-F06-S02`, `V4B-F06-S03`

Completed:
- Destructive-action confirmation dialogs audited and present: `ApplicationDetailView` (delete application, export with unsupported claims), `PersonaDetailView` (delete persona) — all use `confirmationDialog` with `titleVisibility: .visible`
- Archive actions are reversible with one tap — no confirmation required per macOS HIG
- `AsyncOperationState` + `AsyncFeedbackView` replace ad hoc loading states across all async surfaces, making workflow feedback consistent

### V4I-03-G Information Hierarchy

Status:
Completed foundation

Implements:
`V4B-F07-S01`, `V4B-F07-S02`, `V4B-F07-S03`

Completed:
- `ApplicationSummaryHeader` (V4B-F07-S01): title, company, status badge, persona label, fit score %, and "Updated X ago" timestamp all above the fold at the top of ApplicationDetailView
- `ApplicationListView` rows (V4B-F07-S02): 6px left-stripe priority indicator (orange=interview, green=offer, indigo=readyToApply), stale clock badge for apps with no activity >14 days
- `PersonaListView` rows: orange `exclamationmark.circle` for sparse personas (no bullets AND no keywords), orange "No bullets" warning label

### V4I-03-H Contextual Empty States

Status:
Completed foundation

Implements:
`V4B-F08-S01`, `V4B-F08-S02`

Completed:
- `ApplicationListView`: specific copy for empty lane vs. empty all-applications, dual CTA (New Application + Import from URL)
- `PersonaListView`: specific copy explaining why persona is needed, CTA button
- `FitAnalysisSection`: two distinct empty states — "Select a persona" and "Extract keywords first" with specific detail copy explaining what each enables
- `OpportunityQueueView`: specific copy and CTA when no applications exist
- `TemplatesView`: improved copy explaining the value of templates (not just "create one"), CTA button wired to `addTemplate`
- `DashboardView`: three-step onboarding flow with specific guidance for empty workspace

### V4I-03-I Quick Jump and Command Palette

Status:
Completed foundation

Implements:
`V4B-F11-S01`, `V4B-F11-S02`, `V4B-F11-S03`, `V4B-F11-S04`

Completed:
- `CommandPaletteItem` model: label, subtitle, systemImage, kind (navigation/application/persona/action), action closure
- `CommandPaletteView`: floating overlay with backdrop dismiss, search TextField, arrow key navigation, return to execute, escape to dismiss; animated entry/exit
- `CommandPaletteRow`: shows icon, label, subtitle, kind badge; highlights selected row with accent background
- Items indexed from live store: actions (New Application, New Persona), navigation (all AppSection cases), applications (most recent 20 non-archived), personas (all non-archived)
- ⌘K bound via hidden `.keyboardShortcut` Button in RootView overlay
- Palette wired into `RootView` with `@State private var isShowingCommandPalette` and animated overlay

### V4I-03-J Keyboard Shortcuts

Status:
Completed foundation

Implements:
`V4B-F12-S01`, `V4B-F12-S02`, `V4B-F12-S03`

Completed:
- ⌘N — New Application (wired to sidebar Quick Actions button)
- ⌘⇧P — New Persona (wired to sidebar Quick Actions button)
- ⌘⇧I — Import Job from URL (wired to import button in ApplicationListView)
- ⌘K — Open Command Palette (hidden overlay button in RootView)
- ⌘, — Open Settings (hidden overlay button in RootView, standard macOS convention)

### V4I-03-K Inline Status and Notes Editing

Status:
Completed foundation

Implements:
`V4B-F13-S01`, `V4B-F13-S02`, `V4B-F13-S03`

Completed:
- `StatusPickerPopover` and `QuickNotePopover` shared components in `Components/InlineEditingPopovers.swift`
- `ApplicationListView` rows: note icon button (popover for quick note append) + tappable status badge (popover with all statuses)
- `OpportunityQueueView` rows: same inline note and status popovers
- `AppStore.updateApplicationStatus(_:for:)` and `AppStore.appendNote(_:to:)` — both update `updatedAt` and trigger persistence
- Note appending is non-destructive: appended with double newline separator, never overwrites
- `updateStatus` and `appendNote` closures passed from RootView via AppStore methods

### V4I-03-L Consistent Async Feedback

Status:
Completed foundation

Implements:
`V4B-F14-S01`, `V4B-F14-S02`, `V4B-F14-S03`

Completed:
- `AsyncOperationState` enum: `.idle`, `.running(message:)`, `.succeeded(message:)`, `.failed(message:)` with `isRunning` helper
- `AsyncFeedbackView` reusable component: spinner + caption for running, green checkmark label for succeeded, red exclamationmark label for failed, nothing for idle
- `ApplicationDetailView` refactored: `keywordState`, `coverLetterState`, `reviewState` replace all ad hoc `@State` booleans and error strings
- Keyword extraction: shows "N keywords extracted." on success, specific failure message on error
- Cover letter generation: shows "Generating draft…" while running, "Draft generated." on success, specific error on failure
- Resume review: shows "Analyzing resume fit…" overlay while running, error message below row on failure

### V4I-03-M Tooltips and Contextual Explanations

Status:
Completed foundation

Implements:
`V4B-F15-S01`, `V4B-F15-S02`, `V4B-F15-S03`, `V4B-F15-S04`

Completed:
- Fit score percentage: `.help()` explaining the scoring formula (matched + 0.5×partial / total) and the ≥70%/40-69%/<40% thresholds
- Confidence badge: `.help()` on both the badge itself and the parent HStack explaining what drives confidence level
- Matched/partial/missing chips: individual `.help()` explaining what each category means (all tokens found, some tokens, none)
- Gap section label: `.help()` explaining gaps are keywords with no or weak persona coverage
- Partial matches section label: `.help()` explaining full-phrase inclusion improves score
- Matched section label: `.help()` confirming covered keywords
- `ApplicationSummaryHeader` fit score: `.help()` from confidence explanation (existing)

### V4I-03-N P1: Fit Score History

Status:
Not started

Implements:
`V4B-F09-S01`

Work:
- extend `FitScore` model to store a timestamped history of evaluations
- add compact score history display in the fit score view
- write basic persistence test for score history

### V4I-03-O P1: Priority Queue Filters

Status:
Not started

Implements:
`V4B-F10-S01`, `V4B-F10-S02`

Work:
- add persona filter to `OpportunityQueueView`
- add minimum fit threshold filter
- persist filter state within the session (not across restarts — no need to over-engineer)
- write deterministic tests for filter logic

## V4I-04 Sequencing

Recommended build order:

1. `V4I-03-A` Fit Scoring Engine — foundational; gap detection and recommendations depend on it
2. `V4I-03-C` Gap Detection — builds on scoring; can be validated independently
3. `V4I-03-B` Opportunity Queue — needs fit scores; enables recommendation surfaces
4. `V4I-03-G` Information Hierarchy — UX foundation; restructures existing views to carry new data
5. `V4I-03-E` Navigation Simplification — restructures navigation to surface new features naturally
6. `V4I-03-I` Quick Jump / Command Palette — reduces navigation friction; can proceed once nav structure is stable
7. `V4I-03-J` Keyboard Shortcuts — low risk; can be done in parallel with palette work
8. `V4I-03-L` Consistent Async Feedback — audit and unify after all new async surfaces exist
9. `V4I-03-M` Tooltips and Contextual Explanations — copy and wiring after intelligence views are stable
10. `V4I-03-H` Contextual Empty States — fills in guidance after new surfaces exist
11. `V4I-03-F` Workflow Streamlining — polish layer; can proceed in parallel with empty states
12. `V4I-03-K` Inline Status and Notes Editing — queue view must exist first
13. `V4I-03-D` Recommendation Surfaces — requires scoring + queue; surfaces intelligence on dashboard
14. `V4I-03-N` Fit Score History — P1; can be deferred until P0 is stable
15. `V4I-03-O` Priority Queue Filters — P1; can be deferred until P0 is stable

Why this order:

- scoring must exist before any intelligence feature can be built
- gap detection validates the scoring model against real use cases before queue and recommendations rely on it
- UX restructuring should happen after new data surfaces exist so layouts can be designed with real content
- command palette and shortcuts are lower-risk additions that can slot in once navigation is stable
- async feedback and tooltips are audits of existing surfaces — they happen after those surfaces are built
- inline editing requires the queue view to exist
- P1 items are deferred to avoid blocking the P0 ship gate

## V4I-05 Technical Considerations

- fit scoring should be local and deterministic — no network required
- score computation should be fast enough for on-demand recalculation; no background polling needed initially
- `FitScore` and `GapReport` should be computable on demand, not stored as mutable model state (avoids stale data issues)
- UX changes must be backward compatible — all V1-V3 data must load and be usable without migration
- navigation restructuring should use the same SwiftUI navigation stack patterns already established
