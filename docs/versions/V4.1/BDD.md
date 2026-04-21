# RoleForge V4.1 Behavior Spec

> See [PROJECT_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/PROJECT_PLAN.md) for execution priorities, [ROADMAP.md](/Users/joshuajenks/Projects/RoleForge/docs/ROADMAP.md) for long-term direction, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for the numbering rules used in this document.

## 1. Purpose

This document defines expected V4.1 behavior in behavior-driven form.

It is the shipping contract for product, engineering, QA, and future AI-assisted implementation.

V4.1 goal:

Take the full V1–V4 feature set and make it easier to use through UX polish and internal codebase refactoring that improves maintainability without breaking existing workflows.

## 2. V4.1 Product Rules

- `V41B-R01` No existing V1–V4 workflow may be broken, hidden, or made harder to reach.
- `V41B-R02` Refactors must not change user-visible behavior — only internal structure.
- `V41B-R03` UX polish must reduce interaction steps, not just rearrange them.
- `V41B-R04` File decomposition must leave each file with a single, clear responsibility.
- `V41B-R05` All existing tests must continue to pass after any refactor.
- `V41B-R06` New view models must not introduce new persistence paths — they coordinate existing state only.
- `V41B-R07` No new network calls, AI operations, or data models may be introduced under the guise of polish.
- `V41B-R08` All existing V1B, V4B requirement behaviors must remain satisfied post-refactor.

## 3. V4.1 Scope

In scope:

- `V41B-SCP01` decomposing oversized view files into focused sub-view components
- `V41B-SCP02` extracting view models to hold coordination logic out of views
- `V41B-SCP03` splitting `AppStore` into purpose-specific sub-stores behind a unified facade
- `V41B-SCP04` rationalizing navigation and column state into a coordinator type
- `V41B-SCP05` improving empty state, loading state, and error feedback visual quality
- `V41B-SCP06` reducing interaction steps for the highest-frequency daily actions
- `V41B-SCP07` improving discoverability of secondary actions (context menus, keyboard shortcuts)
- `V41B-SCP08` enforcing consistent naming conventions across files, types, and symbols
- `V41B-SCP09` making async AI operation feedback (progress, success, failure) more consistent

Out of scope:

- `V41B-OOS01` new AI capabilities or backends
- `V41B-OOS02` new data models or persistence schema changes
- `V41B-OOS03` new intelligence features or fit scoring changes
- `V41B-OOS04` cloud sync or network features
- `V41B-OOS05` navigation redesign that requires relearning paths
- `V41B-OOS06` V5 contact intelligence work
- `V41B-OOS07` new import providers
- `V41B-OOS08` changing the core `AIClient` protocol surface

## 4. V4.1 Quality Bar

- `V41B-QB01` No regression in any V1–V4 behavior after refactor.
- `V41B-QB02` No file in `Sources/RoleForgeCore/` exceeds 400 lines after decomposition.
- `V41B-QB03` Business logic does not live directly inside SwiftUI `body` computations.
- `V41B-QB04` All persisted data migrates cleanly from prior versions.
- `V41B-QB05` All existing automated tests pass.
- `V41B-QB06` Common actions (status update, note entry, cover letter access) reachable in ≤2 taps from application detail.
- `V41B-QB07` Empty states guide the user toward a next action, not just display placeholder text.
- `V41B-QB08` AI operation feedback (loading, error, success) is consistent across all surfaces that invoke AI.

## 5. P0 - Must Ship For V4.1

## [V41B-F01] ApplicationDetailView Decomposition

Priority: `P0`

### [V41B-F01-S01] Cover letter panel is a standalone component

Given a user views an application with a cover letter  
When the application detail is displayed  
Then the cover letter content, version history, and editing controls are rendered by a dedicated `CoverLetterPanel` component  
And removing that component does not affect other panels in the same view

### [V41B-F01-S02] Resume review panel is a standalone component

Given a user views an application's resume review  
When the resume review section is displayed  
Then it is rendered by a dedicated `ResumeReviewPanel` component  
And it receives its data through a clean interface, not by reading AppStore directly

### [V41B-F01-S03] AI action panel is a standalone component

Given a user can trigger AI operations from application detail  
When the AI action buttons are displayed  
Then they are rendered by a dedicated `AIActionsPanel` component  
And that component receives its state and callbacks from the parent view or view model

### [V41B-F01-S04] Attachment panel is a standalone component

Given a user views application attachments  
When the attachment list is displayed  
Then it is rendered by a dedicated `AttachmentPanel` component  
And import, preview, and deletion actions are handled within that component

### [V41B-F01-S05] Notes and timeline panel is a standalone component

Given a user views application notes and history  
When the notes section is displayed  
Then it is rendered by a dedicated `NotesTimelinePanel` component  
And status timeline entries are rendered consistently with the rest of the timeline system

### [V41B-F01-S06] ApplicationDetailView delegates to a view model

Given the ApplicationDetailView coordinates multiple panels and AI state  
When the view is loaded  
Then an `ApplicationDetailViewModel` holds all non-rendering coordination logic  
And the view body only reads observable state and calls view model methods

## [V41B-F02] AppStore Decomposition

Priority: `P0`

### [V41B-F02-S01] Template logic is extracted into a TemplateStore

Given `AppStore` currently owns all template CRUD, duplication, and defaults  
When V4.1 decomposition is complete  
Then a `TemplateStore` type encapsulates template operations  
And `AppStore` delegates to `TemplateStore` for all template mutations  
And no existing call site requires changes to use the feature

### [V41B-F02-S02] Application logic is extracted into an ApplicationStore

Given `AppStore` currently owns all application CRUD and status transitions  
When V4.1 decomposition is complete  
Then an `ApplicationStore` type encapsulates application operations  
And `AppStore` delegates to `ApplicationStore` for all application mutations

### [V41B-F02-S03] Persona logic is extracted into a PersonaStore

Given `AppStore` currently owns all persona, resume, and bullet operations  
When V4.1 decomposition is complete  
Then a `PersonaStore` type encapsulates persona operations  
And `AppStore` delegates to `PersonaStore` for all persona mutations

### [V41B-F02-S04] AppStore remains the single public facade

Given sub-stores are introduced  
When views and other consumers access state  
Then they continue to access it through `AppStore`  
And no view imports or depends on a sub-store type directly

## [V41B-F03] Navigation Coordinator

Priority: `P0`

### [V41B-F03-S01] Column and sidebar selection state lives outside RootView

Given `RootView` currently holds all navigation state as local `@State`  
When V4.1 decomposition is complete  
Then a `NavigationCoordinator` observable type holds column visibility, sidebar selection, and detail navigation state  
And `RootView` reads from and writes to the coordinator rather than managing state inline

### [V41B-F03-S02] Navigation coordinator is injectable for testing

Given the coordinator holds navigation state  
When automated tests exercise navigation behavior  
Then the coordinator can be initialized with predetermined state  
And tests do not depend on SwiftUI presentation to verify navigation logic

## [V41B-F04] HallucinationDetector Extraction

Priority: `P0`

### [V41B-F04-S01] HallucinationDetector is a standalone file

Given `HallucinationDetector` is currently a private struct inside `ApplicationDetailView.swift`  
When V4.1 decomposition is complete  
Then it exists as `Sources/RoleForgeCore/AI/HallucinationDetector.swift`  
And it has the same detection logic with no behavior change  
And it carries appropriate access control for its use from the cover letter panel

## 6. P1 - Should Ship For V4.1

## [V41B-F05] Empty State Quality

Priority: `P1`

### [V41B-F05-S01] Empty application list guides toward first action

Given a user has no applications  
When the application list is displayed  
Then the empty state shows a clear, actionable prompt  
And the prompt leads directly to the new-application flow without additional navigation

### [V41B-F05-S02] Empty persona list guides toward persona creation

Given a user has no personas  
When the persona list or selector is displayed  
Then the empty state shows a clear, actionable prompt  
And the prompt leads directly to persona creation

### [V41B-F05-S03] Empty template list guides toward first template

Given a user has no templates  
When the template list is displayed  
Then the empty state shows a clear, actionable prompt  
And the prompt does not just say "No templates"

## [V41B-F06] AI Feedback Consistency

Priority: `P1`

### [V41B-F06-S01] Loading state is shown during all AI operations

Given the user triggers any AI operation (keyword extraction, cover letter drafting, resume review, alignment suggestion)  
When the operation is in progress  
Then a loading indicator is visible  
And the trigger button or control is disabled to prevent duplicate submissions

### [V41B-F06-S02] Error state is shown when an AI operation fails

Given an AI operation fails  
When the failure occurs  
Then a visible, non-destructive error message is shown  
And the user can retry without reloading the view

### [V41B-F06-S03] Success confirmation follows AI operations that produce output

Given an AI operation completes successfully  
When the result is displayed  
Then the result is visually distinct from stale or placeholder state  
And the user can tell when output was just generated versus previously saved

## [V41B-F07] Interaction Step Reduction

Priority: `P1`

### [V41B-F07-S01] Application status can be changed from the application list

Given a user wants to update an application's status  
When they view the application list  
Then a status change is available without entering the full application detail view  
(e.g., via context menu, swipe action, or inline control)

### [V41B-F07-S02] Most recent cover letter draft is accessible in one tap from application detail

Given an application has at least one cover letter version  
When the user views the application detail  
Then tapping a single control opens the most recent cover letter draft  
And the user does not need to navigate to a sub-sheet first

## [V41B-F08] Naming and File Convention Enforcement

Priority: `P1`

### [V41B-F08-S01] All view files follow a consistent naming pattern

Given the view layer uses a mix of naming conventions  
When V4.1 refactoring is complete  
Then all view files follow the pattern `[Domain][Component]View.swift` or `[Domain][Component]Panel.swift`  
And no view file is named with a generic suffix that doesn't indicate its domain

### [V41B-F08-S02] All service and store files follow a consistent naming pattern

Given some service files use `Engine`, some use `Store`, some use `Service`  
When V4.1 refactoring is complete  
Then types that own mutable state use the `Store` suffix  
And stateless computation types use the `Engine` suffix  
And protocol-conforming clients use the `Client` suffix
