# RoleForge V4.1 Implementation Plan

> See [BDD.md](./BDD.md) for the behavior contract, [QA_MATRIX.md](./QA_MATRIX.md) for validation strategy, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for ID conventions.

## Purpose

This document defines implementation slices for V4.1. Each slice targets specific `V41B` behavior IDs and has a clear completion condition.

All slices are refactor-first: no new features, no new data models.

## Slice Sequence

Slices are ordered by dependency and risk. Infrastructure refactors come first because views depend on them.

---

## [V41I-S01] Extract HallucinationDetector

Status: `TODO`  
Refs: `V41B-F04-S01`  
Risk: Low — private type move, no public API change

**What to do:**

1. Create `Sources/RoleForgeCore/AI/HallucinationDetector.swift`
2. Move the `HallucinationDetector` struct from `ApplicationDetailView.swift` into it
3. Adjust access control (`internal` is sufficient since it stays in `RoleForgeCore`)
4. Delete the original declaration from `ApplicationDetailView.swift`
5. Verify `swift build` succeeds

**Completion condition:**

- `HallucinationDetector.swift` exists as a standalone file
- `ApplicationDetailView.swift` no longer contains the type definition
- `swift build` clean

---

## [V41I-S02] Extract AppStore Sub-Stores

Status: `TODO`  
Refs: `V41B-F02-S01`, `V41B-F02-S02`, `V41B-F02-S03`, `V41B-F02-S04`  
Risk: Medium — must preserve all `AppStore` public interface; no view call sites should change

**What to do:**

1. Create `Sources/RoleForgeCore/App/TemplateStore.swift`
   - Move all template CRUD, duplication, and selection logic from `AppStore`
   - `TemplateStore` is `@Observable`, `internal`
2. Create `Sources/RoleForgeCore/App/ApplicationStore.swift`
   - Move all application CRUD, status transitions, and archiving from `AppStore`
   - `ApplicationStore` is `@Observable`, `internal`
3. Create `Sources/RoleForgeCore/App/PersonaStore.swift`
   - Move all persona, resume version, and achievement bullet operations from `AppStore`
   - `PersonaStore` is `@Observable`, `internal`
4. Update `AppStore` to:
   - hold references to all three sub-stores
   - forward all public `var` and `func` to the appropriate sub-store
   - remain the single `public` type views depend on
5. Ensure `persist()` still triggers on all mutations (sub-stores call back or `AppStore` observes them)
6. Verify `swift build` and `swift test` both pass

**Completion condition:**

- `AppStore.swift` is under 300 lines
- Each sub-store file is under 250 lines
- All public `AppStore` API is unchanged
- All existing tests pass

---

## [V41I-S03] NavigationCoordinator

Status: `TODO`  
Refs: `V41B-F03-S01`, `V41B-F03-S02`  
Risk: Medium — touches `RootView` which is 410 lines; risk is UI regression in navigation state

**What to do:**

1. Create `Sources/RoleForgeCore/Features/NavigationCoordinator.swift`
   - `@Observable`, `internal`
   - Properties: `selectedPersonaID`, `selectedApplicationID`, `selectedTemplateID`, `sidebarSelection`, `columnVisibility`
2. Update `RootView` to:
   - instantiate `NavigationCoordinator` as an environment object or `@State` property
   - read all navigation state from coordinator
   - write all navigation state through coordinator
3. Remove the `@State` navigation properties currently inlined in `RootView`
4. Verify navigation behavior is unchanged: selecting a persona, application, or template still renders the correct detail column

**Completion condition:**

- `NavigationCoordinator.swift` exists
- `RootView.swift` is under 250 lines
- Navigation behavior is unchanged (manual QA pass)
- `swift build` clean

---

## [V41I-S04] ApplicationDetailView — Panel Decomposition

Status: `TODO`  
Refs: `V41B-F01-S01` through `V41B-F01-S06`  
Risk: High — largest file in the codebase; decompose carefully to avoid view state breakage

**Decomposition target files:**

| Panel | File | Lines (est.) |
|---|---|---|
| `CoverLetterPanel` | `Features/Applications/CoverLetterPanel.swift` | ~200 |
| `ResumeReviewPanel` | `Features/Applications/ResumeReviewPanel.swift` | ~120 |
| `AIActionsPanel` | `Features/Applications/AIActionsPanel.swift` | ~100 |
| `AttachmentPanel` | `Features/Applications/AttachmentPanel.swift` | ~120 |
| `NotesTimelinePanel` | `Features/Applications/NotesTimelinePanel.swift` | ~120 |
| `ApplicationDetailViewModel` | `Features/Applications/ApplicationDetailViewModel.swift` | ~150 |

**What to do:**

1. Create `ApplicationDetailViewModel.swift`
   - `@Observable`, `@MainActor`
   - Move AI task state (`isGeneratingCoverLetter`, `isRunningResumeReview`, etc.) into it
   - Move all `async` AI calls triggered from the view into it
   - View reads observable state; view model triggers AI and updates state
2. Create each panel file in order (least coupled first):
   - `NotesTimelinePanel` — reads `application.notes`, `application.statusHistory`; no AI state
   - `AttachmentPanel` — reads `application.attachments`; calls back to store for file operations
   - `ResumeReviewPanel` — wraps existing `ResumeReviewView`; reads view model review state
   - `AIActionsPanel` — shows AI trigger buttons; reads and writes view model state
   - `CoverLetterPanel` — cover letter display, version history, editing; highest complexity
3. Update `ApplicationDetailView` to compose the panels; no logic remains inline
4. Verify the full application detail flow works end-to-end (manual QA pass)

**Completion condition:**

- `ApplicationDetailView.swift` is under 150 lines
- Each panel file is under 250 lines
- `ApplicationDetailViewModel.swift` is under 200 lines
- `HallucinationDetector` calls work correctly through the extracted reference (from V41I-S01)
- `swift build` clean
- Manual QA: cover letter drafting, resume review, attachment add/delete, status change all work

---

## [V41I-S05] Empty State Quality

Status: `TODO`  
Refs: `V41B-F05-S01`, `V41B-F05-S02`, `V41B-F05-S03`  
Risk: Low — additive UI change

**What to do:**

For each primary list (applications, personas, templates):

1. Identify the existing empty state (if any) — most are simple "No items" text
2. Replace with a `ContentUnavailableView`-style component or equivalent that:
   - names what is missing (e.g., "No Applications Yet")
   - has a subtitle explaining the value of adding one
   - has a primary action button that opens the creation flow directly
3. Do not add empty states to secondary or filter views — only primary list views

**Completion condition:**

- Application list, persona list, and template list all have actionable empty states
- `swift build` clean
- Manual QA: each empty state displays correctly and the action button works

---

## [V41I-S06] AI Feedback Consistency

Status: `TODO`  
Refs: `V41B-F06-S01`, `V41B-F06-S02`, `V41B-F06-S03`  
Risk: Low — UI state polish; all AI calls already exist

**What to do:**

1. Audit all AI trigger points: keyword extraction, cover letter drafting, resume review, honest alignment suggestion
2. For each, verify:
   - a loading indicator is shown while in-flight
   - the trigger button is disabled while in-flight
   - an error is surfaced if the call fails (non-dismissing, non-destructive)
   - the result is visually distinct from stale or placeholder state
3. Extract a shared `AsyncFeedbackState<T>` or similar type if the same pattern repeats more than twice across the view model

**Completion condition:**

- All 4 AI operation types show consistent loading/error/success states
- No duplicate submissions are possible (buttons disabled during flight)
- `swift build` clean

---

## [V41I-S07] Interaction Step Reduction

Status: `TODO`  
Refs: `V41B-F07-S01`, `V41B-F07-S02`  
Risk: Low to Medium — adds context menu or swipe action to existing list; must not disrupt tap-to-open

**What to do:**

1. Application list status change:
   - Add a `.contextMenu` to `ApplicationListRow` (or equivalent) with status options
   - Tapping a status in the context menu calls `store.updateStatus` directly
   - The row updates reactively — no sheet or navigation needed
2. One-tap cover letter access:
   - If there is a saved cover letter version, add a direct "Open Cover Letter" button to the application detail header or summary section
   - The button opens the most recent draft inline (or a lightweight sheet) without requiring the user to scroll to the cover letter panel first

**Completion condition:**

- Status can be changed from the list via context menu
- Most recent cover letter is accessible in one tap
- Existing tap-to-open list navigation is unchanged
- `swift build` clean

---

## [V41I-S08] Naming Convention Enforcement

Status: `TODO`  
Refs: `V41B-F08-S01`, `V41B-F08-S02`  
Risk: Low — file and type renames; requires updating all import references

**What to do:**

1. Audit all view files for naming consistency: `[Domain][Component]View.swift` or `[Domain][Component]Panel.swift`
2. Audit service/store/engine/client type names:
   - State-owning types end in `Store`
   - Stateless computation types end in `Engine`
   - Protocol-conforming API clients end in `Client`
3. Rename any file or type that violates the pattern
4. Update all references (SPM target has no module boundaries to worry about here)

**Completion condition:**

- No view file uses a generic or inconsistent suffix
- All stores, engines, and clients follow the naming convention
- `swift build` clean

---

## Slice Dependency Order

```
V41I-S01  (HallucinationDetector extract)
    ↓
V41I-S02  (AppStore sub-stores)
    ↓
V41I-S03  (NavigationCoordinator)
    ↓
V41I-S04  (ApplicationDetailView decomposition) ← depends on S01 for HallucinationDetector location
    ↓
V41I-S05  (Empty state quality)       ← independent, can run parallel with S06, S07, S08
V41I-S06  (AI feedback consistency)   ← independent after S04 view model exists
V41I-S07  (Interaction step reduction)← independent after S04 panel split
V41I-S08  (Naming convention)         ← last — rename after structure is stable
```
