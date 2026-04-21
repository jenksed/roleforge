# V1 Manual QA Commands

This document captures the command path used for the current macOS live-app QA work and the scriptable version of that flow.

Use [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V1/BDD.md) as the source behavior contract when running these walkthroughs. The sections below reference the exact `V1B-*` scenarios they are intended to validate.

Use it when gathering evidence for:

- `V1B-F01` first-run experience
- `V1B-F09` through `V1B-F10` import review and commit behavior
- `V1B-F15` cover letter drafting and review
- `V1B-F07` templates library reachability
- `V1B-F17` AI backend visibility
- `V1B-F21` safe recovery
- `V1B-F23` export and portability
- `V1B-F24` navigation responsiveness
- any future V1 pass that needs reproducible macOS smoke evidence before a human interaction pass

## 1. Direct Commands

These were the core commands used during the current session.

Launch the app:

```sh
swift run RoleForge
```

Confirm macOS UI scripting is enabled:

```sh
osascript -e 'tell application "System Events" to UI elements enabled'
```

Confirm the process exists:

```sh
osascript -e 'tell application "System Events" to exists process "RoleForge"'
```

List sidebar rows:

```sh
osascript -e 'tell application "System Events" to tell process "RoleForge" to tell window 1 to tell group 1 to tell splitter group 1 to tell group 1 to tell scroll area 1 to tell outline 1
set output to ""
set i to 1
repeat with r in rows
set rowTexts to value of every static text of UI elements of r
set output to output & i & ":" & rowTexts & linefeed
set i to i + 1
end repeat
return output
end tell'
```

Select a sidebar row:

```sh
osascript -e 'tell application "System Events" to tell process "RoleForge" to tell window 1 to tell group 1 to tell splitter group 1 to tell group 1 to tell scroll area 1 to tell outline 1 to select row 8'
```

Read visible static text from the right-hand detail pane:

```sh
osascript -e 'tell application "System Events" to tell process "RoleForge" to tell window 1 to tell group 1 to tell splitter group 1 to tell group 3 to get value of every static text'
```

Read rows from the middle list pane:

```sh
osascript -e 'tell application "System Events" to tell process "RoleForge" to tell window 1 to tell group 1 to tell splitter group 1 to tell group 2 to tell scroll area 1 to tell outline 1
set output to ""
set i to 1
repeat with r in rows
set rowTexts to value of every static text of UI elements of r
set output to output & i & ":" & rowTexts & linefeed
set i to i + 1
end repeat
return output
end tell'
```

## 2. Scripted Smoke Pass

Use the reusable script for the repeatable parts of the live QA pass:

```sh
zsh scripts/qa/live-ui-smoke.sh
```

This script:

- launches `RoleForge`
- checks that `System Events` UI scripting is available
- captures sidebar row labels
- captures Dashboard, Analytics, and Settings visible text
- captures Templates and Applications list rows
- writes a markdown report under `.build/`

Useful variants:

Run against a clean temporary app-support directory:

```sh
zsh scripts/qa/live-ui-smoke.sh --isolated
```

Keep the app running after the smoke pass:

```sh
zsh scripts/qa/live-ui-smoke.sh --keep-running
```

Write the report to a specific location:

```sh
zsh scripts/qa/live-ui-smoke.sh --report /tmp/roleforge-ui-smoke.md
```

If your execution environment refuses direct workspace-script execution, prefer the `zsh ...` form above.

## 3. Workflow Expectation

Use the script first to gather fast evidence and catch environment issues.

Then run the remaining human interaction pass for:

- true empty-app first-run walkthrough
- import review and commit flows
- destructive confirmation UX
- export discoverability
- AI workflow success/failure behavior

The smoke script is intentionally narrow. It does not replace the full V1 manual QA matrix.

## 4. Human Walkthroughs

These walkthroughs are the manual counterpart to the smoke script. Each one starts with a launch command, then a short human-operated flow tied back to the BDD.

### 4.1 First-Run Empty App

BDD refs:

- `V1B-F01-S01`
- `V1B-F01-S02`
- `V1B-F01-S03`
- `V1B-F02-S02`
- `V1B-F20-S02`

Launch command:

```sh
zsh scripts/qa/live-ui-smoke.sh --isolated --keep-running --report /tmp/roleforge-first-run-smoke.md
```

Human walkthrough:

1. Leave the isolated app window open after the smoke pass completes.
2. Confirm the app opens with no existing personas, applications, or templates.
3. Visit `Dashboard`, `Personas`, and `Applications`.
4. Verify each empty state explains the next useful action rather than looking broken.
5. Create one persona from the guided empty state.
6. Create one manual application after persona setup.
7. Confirm no cloud account or sign-in requirement blocks the flow.

Expected outcomes from the BDD:

- the product guides a new user toward persona setup, resume import, or application creation
- empty-state copy feels intentional rather than broken
- first-run guidance points toward the core workflow, not speculative features
- the core V1 workflow works without an online account

Suggested evidence to record:

- path taken from empty app to first persona and first application
- any empty-state copy that is unclear, missing, or off-contract
- whether the isolated smoke report matches the visible empty-state shell

### 4.2 Templates End To End

BDD refs:

- `V1B-F07-S01`
- `V1B-F07-S02`
- `V1B-F07-S03`
- `V1B-F07-S04`
- `V1B-F08-S01`
- `V1B-F08-S02`
- `V1B-F08-S03`
- `V1B-F08-S04`
- `V1B-F08-S05`

Launch command:

```sh
swift run RoleForge
```

Human walkthrough:

1. Open `Templates`.
2. Create a new workflow template with a type, name, summary, persona context, role lane, instructions, and small defaults.
3. Search for that template by name and one other field such as role lane or summary text.
4. Duplicate the template and change the duplicate so it is visibly distinct.
5. Leave the template detail view and return to confirm edits persisted.
6. Open an application and apply the template.
7. Confirm the template becomes explicitly associated with the application.
8. Confirm persona defaults and reusable notes are applied only where appropriate.
9. Confirm existing application content is not silently overwritten.
10. Open the cover-letter drafting context and verify template influence remains inspectable.

Expected outcomes from the BDD:

- templates can be created, found, duplicated, and edited durably
- template application is explicit
- persona alignment and note prefills are reviewable
- template application does not silently overwrite unrelated user work
- template instructions and tone remain inspectable in drafting context

Suggested evidence to record:

- template fields used in the test
- whether duplicate/edit persistence survives navigation and restart
- what changed on the application after template apply
- whether template influence is visible in the draft context

### 4.3 Import Review And Manual Fallback

BDD refs:

- `V1B-F09-S01`
- `V1B-F09-S02`
- `V1B-F09-S03`
- `V1B-F09-S04`
- `V1B-F09-S05`
- `V1B-F09-S06`
- `V1B-F10-S01`
- `V1B-F10-S02`
- `V1B-F10-S03`
- `V1B-F11-S01`
- `V1B-F22-S02`

Launch command:

```sh
swift run RoleForge
```

Human walkthrough:

1. Open `Applications`.
2. Run `Import from URL` for a supported Greenhouse, Indeed, or LinkedIn posting.
3. Verify the provider is detected and the review sheet appears before commit.
4. Confirm imported fields display confidence states such as confirmed, needs review, or partial.
5. If the import is weak, verify the UI warns that extraction may be incomplete and requires explicit confirmation.
6. Create the application only after reviewing the parsed fields.
7. Repeat the flow from an existing application using refresh/update mode and verify selective replacement of title, company, link, and job description.
8. Run one unsupported-source URL and verify the product fails clearly without dropping the pasted URL.
9. Run one blocked or parse-failed source and verify provider-specific failure plus preserved-link manual fallback.
10. If you can reproduce a strong duplicate match, verify the duplicate warning appears before another record is created.

Expected outcomes from the BDD:

- supported providers are limited to Greenhouse, Indeed, and LinkedIn in V1
- import uses review-before-commit
- confidence is visible on imported fields
- unsupported or broken imports preserve progress and direct the user to manual fallback
- low-trust records are not silently created
- strong duplicate matches warn before duplicate creation

Suggested evidence to record:

- the exact URL used for each pass
- provider detected
- confidence categories shown in the review sheet
- whether URL and partial progress were preserved on failure
- whether duplicate warning appeared and what choice was made

### 4.4 AI Backend Visibility And Cover Letter Flow

BDD refs:

- `V1B-F15-S01`
- `V1B-F15-S03`
- `V1B-F15-S04`
- `V1B-F15-S05`
- `V1B-F16-S01`
- `V1B-F16-S02`
- `V1B-F16-S03`
- `V1B-F17-S01`
- `V1B-F17-S02`
- `V1B-F17-S03`
- `V1B-F22-S01`
- `V1B-F22-S03`
- `V1B-F24-S02`

Launch command:

```sh
swift run RoleForge
```

Human walkthrough:

1. Open `Settings` and record the active backend, availability state, active profile, and limitation copy.
2. Open an application with a linked persona and a non-empty job description.
3. Attempt cover letter drafting with the current backend state.
4. If the backend is disabled or unavailable, verify the product explains the limitation and preserves the rest of the workflow state.
5. If a functioning backend is available, generate a draft and open draft review.
6. Confirm the user can inspect context such as persona used, resume source presence, job description presence, template influence, and backend used.
7. Save a draft version, edit the draft, and confirm saved content remains available.
8. Attempt drafting with missing prerequisites such as no persona or empty job description and verify the workflow does not pretend to succeed.

Expected outcomes from the BDD:

- backend state is visible in practical human terms
- backend limitations are visible where they matter
- draft generation requires meaningful inputs
- failures are visible and actionable without destroying existing content
- users can review, edit, save, and continue from saved drafts
- provenance and template influence remain lightweight but inspectable

Suggested evidence to record:

- backend state shown in Settings
- whether a working state appeared during long-running AI work
- whether existing draft content survived failures
- what provenance fields were visible during draft review

### 4.5 Safe Recovery, Attachments, And Export

BDD refs:

- `V1B-F18-S01`
- `V1B-F18-S02`
- `V1B-F18-S03`
- `V1B-F21-S01`
- `V1B-F21-S02`
- `V1B-F21-S03`
- `V1B-F21-S04`
- `V1B-F23-S01`
- `V1B-F23-S02`
- `V1B-F23-S03`

Launch command:

```sh
swift run RoleForge
```

Human walkthrough:

1. Attach one job-specific file to an application.
2. Confirm the attachment appears in the application-scoped surface and remains clearly distinct from persona resumes.
3. Save or confirm one cover-letter version exists for the application.
4. Export a generated or tailored document and note the destination path shown by the app.
5. Confirm the internal application record did not change unexpectedly after export.
6. Archive and restore one persona and one application.
7. Attempt one destructive delete action and verify the app requires explicit confirmation before completion.
8. Restart the app and confirm attachments, saved drafts, restored records, and export-related in-app state remain coherent.

Expected outcomes from the BDD:

- application attachments are job-specific and distinct from persona assets
- attachments persist across restart and delete safely
- archive is reversible
- destructive deletes require confirmation and do not silently destroy important work
- saved drafts remain recoverable
- exports create external files without mutating internal records
- exported file location is understandable

Suggested evidence to record:

- attached file name and where it appeared
- confirmation copy shown before destructive delete
- whether archive and restore returned the record intact
- export destination shown to the user
- any mismatch between exported file behavior and in-app record state

### 4.6 Navigation And Responsiveness Pass

BDD refs:

- `V1B-F06-S05`
- `V1B-F24-S01`
- `V1B-F24-S02`
- `V1B-F24-S03`

Launch command:

```sh
zsh scripts/qa/live-ui-smoke.sh --report /tmp/roleforge-responsive-smoke.md
```

Human walkthrough:

1. After the smoke pass, relaunch the app normally if you need to keep interacting.
2. Move through `Dashboard`, `Personas`, `Applications`, `Templates`, `Analytics`, and `Settings`.
3. Change one search term and one filter in a populated list view.
4. Start one parsing or AI-related task if available.
5. Confirm the app shows a working state instead of feeling frozen.
6. Continue navigating during or immediately after the long-running task and note whether the app remains responsive.

Expected outcomes from the BDD:

- core navigation feels responsive for normal-use data volumes
- search and filters remain understandable and quick
- long-running work shows an intentional working state
- the app does not feel frozen during local processing

Suggested evidence to record:

- whether any sidebar or list transition felt slow or blocked
- whether working state appeared for long-running tasks
- whether the app remained usable while parsing or AI work ran
