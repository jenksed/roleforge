# RoleForge V4 Behavior Spec

> See [PROJECT_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/PROJECT_PLAN.md) for execution priorities, [ROADMAP.md](/Users/joshuajenks/Projects/RoleForge/docs/ROADMAP.md) for long-term direction, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for the numbering rules used in this document.

## 1. Purpose

This document defines expected V4 behavior in behavior-driven form.

It is the shipping contract for product, engineering, QA, and future AI-assisted implementation.

V4 goal:

Help users choose where to spend effort through fit scoring and opportunity prioritization, while simplifying and optimizing the UI to reduce friction across all workflows.

## 2. V4 Product Rules

- `V4B-R01` Fit scores must be grounded in actual persona evidence and job requirements, not speculation.
- `V4B-R02` Gap recommendations must be honest about what evidence is missing, not fabricated.
- `V4B-R03` UX changes must not break or invalidate V1-V3 learned workflows.
- `V4B-R04` Intelligence surfaces must be dismissable and transparent about their inputs.
- `V4B-R05` Prioritization suggestions are advisory — users remain in control.
- `V4B-R06` All scoring and ranking must be explainable to the user on request.
- `V4B-R07` UX simplifications must reduce steps to common actions, not just rearrange them.
- `V4B-R08` Local-first privacy is maintained — no opportunity data leaves the device.

## 3. V4 Scope

In scope:

- `V4B-SCP01` job fit scoring across persona, skills, and evidence
- `V4B-SCP02` opportunity prioritization queue and sorting
- `V4B-SCP03` gap detection between persona evidence and role requirements
- `V4B-SCP04` recommendation surfaces that suggest which jobs to act on
- `V4B-SCP05` navigation restructuring to reduce path depth and surface key actions
- `V4B-SCP06` workflow streamlining for common repeated tasks
- `V4B-SCP07` improved information hierarchy across application, persona, and dashboard views
- `V4B-SCP08` contextual empty states that guide next useful action

Out of scope:

- `V4B-OOS01` automated application submission
- `V4B-OOS02` externally sourced job recommendations or feeds
- `V4B-OOS03` cloud sync or shared data
- `V4B-OOS04` scoring based on market salary or external benchmarks
- `V4B-OOS05` full redesign that requires relearning core V1-V3 navigation
- `V4B-OOS06` recruiter-facing features
- `V4B-OOS07` relationship CRM (V5 scope)
- `V4B-OOS08` predictive analytics detached from actual evidence

## 4. V4 Quality Bar

- `V4B-QB01` Fit scores never mislead — they reflect only what the user has entered.
- `V4B-QB02` Gap detection never invents gaps that cannot be traced to a real requirement.
- `V4B-QB03` UX changes leave all V1 data intact and accessible.
- `V4B-QB04` Intelligence features degrade gracefully with sparse data.
- `V4B-QB05` Simplified navigation does not hide or bury existing functionality.
- `V4B-QB06` The product remains usable offline; intelligence features work without network.
- `V4B-QB07` Users can dismiss or ignore all scoring and recommendation surfaces.

## 5. P0 - Must Ship For V4

## [V4B-F01] Fit Scoring

Priority: `P0`

### [V4B-F01-S01] User sees a fit score for a job against a persona

Given a user has a job application and a linked persona with resume evidence  
When they view the application detail  
Then a fit score is visible that reflects alignment between the persona evidence and the job requirements  
And the score is accompanied by a brief explanation of what drove it

### [V4B-F01-S02] Fit score updates when evidence changes

Given a fit score is displayed for an application  
When the user updates the linked persona's evidence or the job description  
Then the fit score reflects the updated inputs on the next evaluation  
And the user is not shown a stale score without indication

### [V4B-F01-S03] Fit score with sparse evidence degrades gracefully

Given a user has a job with little or no linked persona evidence  
When the fit score is requested  
Then the product shows an honest low-confidence score or an explicit message that more evidence is needed  
And no score is fabricated from missing data

### [V4B-F01-S04] User can see what inputs drove the fit score

Given a fit score is shown for an application  
When the user requests an explanation  
Then the product shows which persona evidence, keywords, and job requirements contributed to the score  
And no hidden or unexplainable inputs are used

## [V4B-F02] Opportunity Prioritization

Priority: `P0`

### [V4B-F02-S01] User can view applications sorted by fit

Given a user has multiple active applications with fit scores  
When they open the opportunity queue  
Then applications are shown sorted by fit score from highest to lowest by default  
And the user can change the sort order

### [V4B-F02-S02] Opportunity queue surfaces what needs attention next

Given a user has a mix of high-fit, low-fit, stale, and active applications  
When they view the opportunity queue  
Then applications needing attention are visually distinguished from passive tracking items  
And the queue does not require manual sorting to find actionable items

### [V4B-F02-S03] User can act directly from the queue

Given a user is viewing the opportunity queue  
When they select an application  
Then they are taken directly to the relevant application detail or workflow step  
And no extra navigation is required to start working

## [V4B-F03] Gap Detection

Priority: `P0`

### [V4B-F03-S01] User sees detected gaps between their evidence and a job's requirements

Given a user has a job application and a linked persona  
When gap detection runs  
Then the product shows a list of requirements from the job that are not matched by current persona evidence  
And each gap is traceable to a specific job requirement, not a vague guess

### [V4B-F03-S02] Gap detection distinguishes strong matches from partial matches from unmatched

Given a job with multiple skill requirements  
When gap detection runs against a persona  
Then requirements are grouped into matched, partial, and unmatched categories  
And the user can see which bullets or evidence items drove each match

### [V4B-F03-S03] Gap list is actionable

Given a gap is detected for a requirement  
When the user views that gap  
Then the product suggests a concrete next action — such as adding a bullet, importing more resume content, or noting the gap explicitly  
And the suggestion does not invent experience the user does not have

### [V4B-F03-S04] Gap detection works offline

Given the product is running without network access  
When gap detection runs  
Then the feature works using local persona and job data only  
And no error is shown for the absence of a network connection

## [V4B-F04] Recommendation Surfaces

Priority: `P1`

### [V4B-F04-S01] Dashboard surfaces high-fit applications that have not been acted on

Given a user has multiple applications with varying fit scores  
When they view the dashboard  
Then the dashboard highlights high-fit applications that have no recent activity  
And the user can act on the recommendation with one action

### [V4B-F04-S02] User can dismiss a recommendation without losing the application

Given a recommendation is shown on the dashboard  
When the user dismisses it  
Then the recommendation is removed from the surface  
And the underlying application remains fully intact in the application list

### [V4B-F04-S03] Recommendations are transparent about why they were surfaced

Given a recommendation appears on the dashboard  
When the user inspects it  
Then they can see the reason it was recommended — fit score, staleness, or pending step  
And no unexplained or arbitrary recommendations are shown

## 6. P0 - UX Simplification

## [V4B-F05] Navigation Simplification

Priority: `P0`

### [V4B-F05-S01] Common actions are reachable in fewer steps

Given a user needs to perform a common task — importing a job, starting a draft, or switching personas  
When they are anywhere in the app  
Then the action is reachable within two interactions from the current view  
And no required action is buried in secondary menus or deep navigation

### [V4B-F05-S02] Navigation does not lose context between views

Given a user navigates from a detail view back to a list  
When they return to the list  
Then their previous scroll position and selection state are preserved  
And they do not have to re-navigate to find where they were

### [V4B-F05-S03] Sidebar structure reflects the user's most frequent flows

Given a user has been using the product for multiple sessions  
When they open the app  
Then the sidebar organization reflects the primary workflow entry points — not structural categories  
And rarely used sections do not occupy primary sidebar space

## [V4B-F06] Workflow Streamlining

Priority: `P0`

### [V4B-F06-S01] Repeated setup steps in common workflows are eliminated or remembered

Given a user has performed a workflow — such as drafting a cover letter — multiple times  
When they initiate the same workflow again  
Then previously configured settings and defaults are preserved  
And the user does not re-enter the same choices from scratch each time

### [V4B-F06-S02] Multi-step workflows show clear progress

Given a user is working through a multi-step workflow — such as application creation, import review, or cover letter generation  
When they are mid-flow  
Then the current step and remaining steps are visible  
And they can exit and return without losing progress

### [V4B-F06-S03] Destructive or irreversible actions require one explicit confirmation

Given a user initiates a destructive action — such as deleting an application or removing a persona  
When they trigger the action  
Then a single clear confirmation is required before execution  
And the confirmation message explains what will be lost

## [V4B-F07] Information Hierarchy

Priority: `P0`

### [V4B-F07-S01] Application detail surfaces the most important information at a glance

Given a user opens an application detail view  
When the view loads  
Then the application status, fit score, linked persona, and most recent activity are visible without scrolling  
And secondary information is accessible but not competing for visual priority

### [V4B-F07-S02] Lists use visual hierarchy to distinguish items by importance

Given a user views a list of applications or personas  
When items have varying states — active, stale, archived, high-fit, low-fit  
Then higher-priority or more actionable items are visually distinguished from passive items  
And the distinction is based on content state, not arbitrary ordering

### [V4B-F07-S03] Dense views are simplified without hiding necessary information

Given a view that previously contained many fields or controls  
When the V4 simplified layout is applied  
Then all previously accessible information is still reachable  
And the default visible density is reduced to what is needed for the current task

## [V4B-F08] Contextual Empty States

Priority: `P0`

### [V4B-F08-S01] Empty states guide the next useful action specifically

Given a user lands on a view with no content — no applications, no fit scores, no attachments  
When the empty state is shown  
Then it describes what is missing and suggests the single most useful action to take next  
And it does not show generic placeholder copy

### [V4B-F08-S02] Empty states for intelligence features explain what input is needed

Given a user views a fit score, gap, or recommendation surface that cannot produce output yet  
When the empty state is shown  
Then it explains what evidence or data is missing  
And it provides a direct action to add that data

## [V4B-F11] Quick Jump and Command Palette

Priority: `P0`

### [V4B-F11-S01] User can open a command palette from anywhere in the app

Given a user is anywhere in the app  
When they press ⌘K  
Then a command palette overlay appears  
And it accepts keyboard input immediately without requiring mouse focus

### [V4B-F11-S02] Command palette finds applications, personas, and templates by name

Given the command palette is open  
When the user types part of an application title, persona name, or template name  
Then matching results appear in real time  
And selecting a result navigates directly to that item

### [V4B-F11-S03] Command palette surfaces common actions

Given the command palette is open  
When the user types an action keyword — such as "import", "new application", "draft", or "settings"  
Then the matching action appears as a result  
And activating it triggers the action directly without additional navigation

### [V4B-F11-S04] Command palette is dismissable without side effects

Given the command palette is open  
When the user presses Escape or clicks outside the overlay  
Then the palette closes and the app state is unchanged

## [V4B-F12] Keyboard Shortcuts for Common Actions

Priority: `P0`

### [V4B-F12-S01] Core actions have defined keyboard shortcuts

Given a user is using the app  
When they want to perform a common action — new application, start cover letter draft, import a job, switch persona, open settings  
Then a keyboard shortcut is available for each action  
And the shortcut is consistent with macOS conventions

### [V4B-F12-S02] Keyboard shortcuts are discoverable

Given a user wants to learn available shortcuts  
When they open the app menu or a contextual menu  
Then available shortcuts are shown next to their actions  
And no shortcut exists that cannot be discovered through standard macOS menu inspection

### [V4B-F12-S03] Shortcuts do not conflict with system or standard macOS bindings

Given the full set of defined shortcuts  
When cross-checked against macOS system shortcuts and common app conventions  
Then no conflicts exist with critical system-level bindings  
And shortcuts follow the standard modifier key conventions for macOS apps

## [V4B-F13] Inline Status and Notes Editing

Priority: `P0`

### [V4B-F13-S01] User can change application status from the list or queue view

Given a user is viewing the application list or opportunity queue  
When they interact with the status indicator on an application row  
Then they can change the status without navigating to the detail view  
And the change persists immediately

### [V4B-F13-S02] User can add a quick note from the list or queue view

Given a user is viewing the application list or opportunity queue  
When they trigger the quick note action on an application row  
Then a compact inline or popover input appears  
And the note is appended to the application's notes without replacing existing content

### [V4B-F13-S03] Inline edits are undoable

Given a user makes an inline status change or adds a quick note  
When they undo the action  
Then the change is reverted  
And no data is permanently lost

## [V4B-F14] Consistent Async Feedback

Priority: `P0`

### [V4B-F14-S01] All async operations show non-blocking progress

Given the app is performing an async operation — fit scoring, gap detection, AI draft generation, or job import  
When the operation is running  
Then a non-blocking progress indicator is shown near the relevant surface  
And the rest of the app remains interactive during the operation

### [V4B-F14-S02] Async operations complete with a clear success or failure signal

Given an async operation finishes  
When it succeeds  
Then the result is shown inline at the surface that requested it  
When it fails  
Then a clear, non-destructive error message explains what went wrong and what the user can do next

### [V4B-F14-S03] Async feedback pattern is visually consistent across all surfaces

Given multiple async surfaces exist — fit scoring, gap detection, AI, import  
When any of them shows progress or a result  
Then the visual treatment is consistent: same indicator style, same result presentation pattern, same error format  
And users do not encounter a different feedback vocabulary per feature

## [V4B-F15] Tooltips and Contextual Explanations

Priority: `P0`

### [V4B-F15-S01] Fit score has an inline tooltip explaining the number

Given a fit score is shown for an application  
When the user hovers over or taps the score  
Then a tooltip appears explaining what the score represents and what range is considered strong  
And no navigation away from the current view is required

### [V4B-F15-S02] Gap categories have inline explanations

Given the gap detection view shows matched, partial, and unmatched categories  
When the user hovers over or taps a category label  
Then a tooltip explains what that category means in plain language  
And the explanation is specific enough to guide action

### [V4B-F15-S03] Recommendation cards explain their reasoning inline

Given a recommendation card is shown on the dashboard  
When the user reads the card  
Then the reason for the recommendation is visible without any additional interaction — not hidden behind a tap or hover  
And the reason is written in plain language, not a technical label

### [V4B-F15-S04] Tooltips do not appear for self-explanatory UI

Given standard navigation controls, buttons, and labeled fields  
When no additional explanation is needed  
Then no tooltip is shown  
And tooltips are reserved for non-obvious scores, categories, and intelligence outputs

## 7. P1 - Should Ship For V4

## [V4B-F09] Fit Score History

Priority: `P1`

### [V4B-F09-S01] User can see how fit score changed over time

Given a user has updated a persona or application multiple times  
When they view the fit score surface  
Then a simple history of score changes is accessible  
And each change entry notes what triggered the change

## [V4B-F10] Priority Queue Filters

Priority: `P1`

### [V4B-F10-S01] User can filter the opportunity queue by persona

Given a user has multiple active personas  
When they view the opportunity queue  
Then they can filter the queue to show only applications linked to a specific persona  
And the filter state persists within the session

### [V4B-F10-S02] User can filter the opportunity queue by fit threshold

Given applications have varying fit scores  
When the user wants to focus on high-fit opportunities  
Then they can apply a minimum fit threshold filter  
And applications below the threshold are hidden without being deleted
