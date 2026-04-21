# RoleForge V1 Behavior Spec

> See [PROJECT_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/PROJECT_PLAN.md) for execution priorities, [ROADMAP.md](/Users/joshuajenks/Projects/RoleForge/docs/ROADMAP.md) for long-term direction, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for the numbering rules used in this document.

## 1. Purpose

This document defines expected V1 behavior in behavior-driven form.

It is the shipping contract for product, engineering, QA, and future AI-assisted implementation.

V1 goal:

Complete the in-app workflow so users can run an application process inside RoleForge without relying on scattered external tools.

## 2. V1 Product Rules

- `V1B-R01` RoleForge is local-first by default.
- `V1B-R02` User data should persist across app restarts.
- `V1B-R03` User data remains private by default.
- `V1B-R04` AI supports workflows and judgment; it does not replace judgment.
- `V1B-R05` AI outputs must be grounded in persona, resume, and job inputs.
- `V1B-R06` Templates must be explicit and reviewable.
- `V1B-R07` Imports must fail clearly and fall back cleanly.
- `V1B-R08` Users must be able to recover from normal mistakes.
- `V1B-R09` V1 should reduce application friction, not expand into speculative automation.

## 3. V1 Scope

In scope:

- `V1B-SCP01` persona management
- `V1B-SCP02` application tracking and editing
- `V1B-SCP03` resume asset ingestion for personas
- `V1B-SCP04` reusable templates and application packs
- `V1B-SCP05` supported URL import for job intake
- `V1B-SCP06` keyword extraction and evidence retrieval
- `V1B-SCP07` grounded resume review
- `V1B-SCP08` cover letter drafting, review, save, and export
- `V1B-SCP09` application-scoped attachments
- `V1B-SCP10` notes and timeline metadata needed to manage applications responsibly
- `V1B-SCP11` settings that explain AI availability and current backend state
- `V1B-SCP12` empty states, validation, and failure handling across the core workflow

Out of scope:

- `V1B-OOS01` autonomous application submission
- `V1B-OOS02` browser automation
- `V1B-OOS03` browser extensions
- `V1B-OOS04` bulk imports
- `V1B-OOS05` login-wall scraping workarounds
- `V1B-OOS06` multi-device sync
- `V1B-OOS07` relationship CRM
- `V1B-OOS08` advanced opportunity scoring
- `V1B-OOS09` opaque AI agents that act without review
- `V1B-OOS10` speculative networking automation

## 4. V1 Quality Bar

- `V1B-QB01` No normal-use data loss.
- `V1B-QB02` App launches and remains usable offline for core local workflows.
- `V1B-QB03` AI failures never destroy user work.
- `V1B-QB04` Destructive actions are recoverable where practical and never silent.
- `V1B-QB05` Core flows are understandable without external documentation.
- `V1B-QB06` Imports never silently create low-trust records.
- `V1B-QB07` Exports never mutate internal records.
- `V1B-QB08` Local data remains private by default.

## 5. P0 - Must Ship For V1

## [V1B-F01] First Run Experience

Priority: `P0`

### [V1B-F01-S01] New user reaches first useful state quickly

Given a first-time user opens RoleForge  
When no personas or applications exist  
Then the product should guide them to create a persona, import a resume, or add an application  
And help them reach useful value within minutes

### [V1B-F01-S02] Empty app does not feel broken

Given no data exists  
When the user opens the app  
Then the UI should feel intentional and guided  
And each empty state should explain the next useful action

### [V1B-F01-S03] First-run guidance points toward the core workflow

Given a first-time user is deciding what to do next  
When the product presents empty-state guidance  
Then it should steer them toward persona setup, resume import, and application creation  
And avoid surfacing advanced or speculative features first

## [V1B-F02] Local-First Data Persistence

Priority: `P0`

### [V1B-F02-S01] Existing local data is restored on launch

Given a user has previously created personas, applications, templates, and application assets  
When they relaunch RoleForge  
Then their locally stored data should be restored  
And their workflow state should resume without network dependency

### [V1B-F02-S02] No cloud account is required to use the product

Given a new user opens RoleForge for the first time  
When they start creating personas and applications  
Then they should be able to use the core V1 workflow without creating an online account

### [V1B-F02-S03] Local persistence remains reliable after edits

Given a user edits a persona, application, template, or note  
When the edit is committed  
Then the updated state should persist locally  
And the edit should still be present after app restart

### [V1B-F02-S04] Offline use does not break core workflow

Given the user has no network connectivity  
When they manage personas, applications, templates, notes, or local files  
Then the core local workflow should remain usable  
And only network-dependent operations should degrade

## [V1B-F03] Persona Management

Priority: `P0`

### [V1B-F03-S01] User creates a persona for a professional lane

Given a user wants to apply under a specific professional identity  
When they create a new persona  
Then they should be able to enter a name, headline, summary, keywords, target industries, and seniority  
And the persona should be available for future applications and templates

### [V1B-F03-S02] User maintains multiple personas

Given a user has more than one professional lane  
When they create multiple personas  
Then each persona should remain separate  
And each persona should preserve its own bullets, resume assets, and targeting context

### [V1B-F03-S03] Persona can be archived without losing history

Given a persona is no longer active  
When the user archives it  
Then the persona should be hidden from default active workflows  
But its data should remain recoverable

## [V1B-F04] Persona Resume Assets

Priority: `P0`

### [V1B-F04-S01] User uploads supported resume file types

Given a persona exists  
When the user uploads a `TXT`, `.doc`, or `PDF` resume  
Then the file should be stored with that persona  
And the product should keep file metadata for later reuse

### [V1B-F04-S02] Resume text is extracted when possible

Given a supported resume file has readable text  
When RoleForge processes the file  
Then extracted text should become available to AI workflows  
And the persona should gain stronger grounding context

### [V1B-F04-S03] Failed text extraction does not block storage

Given a resume file is stored but text extraction is weak or unavailable  
When the user continues using the persona  
Then the file should still remain attached to the persona  
And the UI should make clear that direct text grounding may be limited

## [V1B-F05] Application Tracking

Priority: `P0`

### [V1B-F05-S01] User creates an application manually

Given a user wants to track a job manually  
When they create a new application  
Then they should be able to enter company, role title, link, notes, job description, status, and persona

### [V1B-F05-S02] User manages application states

Given an application exists  
When the user changes its status  
Then the application should move through meaningful workflow states such as prospect, drafting, ready, applied, interview, offer, and closed

### [V1B-F05-S03] Archived applications remain recoverable

Given an application is no longer active  
When the user archives it  
Then it should be removable from the active list without being deleted  
And it should remain restorable

## [V1B-F06] Search And Filtering

Priority: `P0`

### [V1B-F06-S01] User searches applications by company or title

Given multiple applications exist  
When the user searches by company or title  
Then matching applications should be easy to find  
And non-matching records should be excluded from the current view

### [V1B-F06-S02] User searches applications by persona

Given applications are linked to personas  
When the user searches by persona name  
Then matching applications should be surfaced clearly

### [V1B-F06-S03] User filters applications by workflow stage

Given applications span multiple workflow stages  
When the user filters by status or stage  
Then the list should show only the matching set

### [V1B-F06-S04] User filters by active versus archived state

Given some applications are archived  
When the user chooses active-only or archived-inclusive views  
Then the list should update clearly without ambiguity

### [V1B-F06-S05] Search and filters remain fast and understandable

Given a user is reviewing an active pipeline  
When they change search terms or filters  
Then the interface should respond quickly  
And the currently applied filters should remain easy to understand

## [V1B-F07] Templates Library

Priority: `P0`

### [V1B-F07-S01] User creates a workflow template

Given a user wants reusable drafting or tailoring guidance  
When they create a template  
Then they should be able to choose a template type  
And enter a name, summary, persona context, role lane, instructions, and small default values

### [V1B-F07-S02] User filters and searches templates

Given the user has multiple templates  
When they browse the templates area  
Then they should be able to filter by type  
And search by name, summary, persona, role lane, or instruction text

### [V1B-F07-S03] User duplicates an existing template

Given a useful template already exists  
When the user duplicates it  
Then RoleForge should create a copy that preserves the existing structure  
And allow the copy to be edited independently

### [V1B-F07-S04] Template edits persist locally

Given a user updates template fields  
When they leave and return to the template  
Then the edits should remain  
And the template should survive restart

## [V1B-F08] Template Application In Workflow

Priority: `P0`

### [V1B-F08-S01] User applies a template to an application

Given an application exists  
And one or more templates are available  
When the user selects and applies a template  
Then the template should become explicitly associated with that application  
And its reusable guidance should be available to downstream drafting behavior

### [V1B-F08-S02] Applying a template can align persona defaults

Given a template has a default persona  
When the user applies that template to an application without a persona  
Then the application may adopt the template's default persona

### [V1B-F08-S03] Applying a template can prefill reusable notes

Given a template contains reusable summary or notes guidance  
When the user applies it  
Then the application notes should be enriched with that guidance in a reviewable way

### [V1B-F08-S04] Template application must not silently overwrite user work

Given a user already has application content  
When they apply a template  
Then the product must not silently overwrite unrelated user-authored content  
And the user should remain in control of resulting changes

### [V1B-F08-S05] Cover letter generation can reference an applied template

Given an application has an applied cover letter or application pack template  
When the user drafts a cover letter  
Then template instructions and tone should be included in the request context  
And the effect should remain inspectable rather than hidden

## [V1B-F09] URL Job Import

Priority: `P0`

### [V1B-F09-S01] User imports a supported job posting into a new application

Given the user has a supported job URL  
When they use `Import from URL` from the applications area  
Then RoleForge should detect the provider  
And fetch and parse the posting  
And show a review step before creating the application

### [V1B-F09-S02] User refreshes an existing application from a URL

Given the user has an existing application open  
When they import a supported job URL into that application  
Then RoleForge should allow selective replacement of title, company, link, and job description

### [V1B-F09-S03] Supported providers are limited in V1

Given a user pastes a job URL  
When the product checks the source  
Then V1 should support Greenhouse, Indeed, and LinkedIn only

### [V1B-F09-S04] Unsupported sources fail clearly

Given the user pastes a job URL from an unsupported source  
When import is attempted  
Then RoleForge should explain that the source is not supported yet  
And preserve a manual fallback path

### [V1B-F09-S05] Blocked or broken parsing degrades gracefully

Given the source is nominally supported but fetching or parsing fails  
When import cannot complete  
Then RoleForge should show a provider-specific failure  
And preserve the original URL  
And direct the user toward manual entry instead of silently creating bad data

### [V1B-F09-S06] Weak extraction triggers caution

Given a provider returns partial or weak content  
When the parsed description is below a reasonable quality threshold  
Then RoleForge should warn that extraction may be incomplete  
And require explicit user confirmation before proceeding

## [V1B-F10] Import Confidence And Review

Priority: `P0`

### [V1B-F10-S01] Parsed fields show confidence

Given a supported job posting has been parsed  
When the import review is shown  
Then imported fields should be visually categorized as confirmed, needs review, or partial  
So the user understands what can be trusted immediately

### [V1B-F10-S02] User reviews imported data before commit

Given a parsed result is available  
When the user is about to create or update an application  
Then RoleForge should require a review step before committing questionable records  
And should not silently create low-confidence applications

### [V1B-F10-S03] Manual fallback preserves progress

Given import could not confidently produce a complete record  
When the user falls back to manual entry  
Then any usable URL or partial field data should remain available  
So the user does not have to restart the workflow from scratch

## [V1B-F11] Duplicate Prevention

Priority: `P0`

### [V1B-F11-S01] Existing application warning appears before duplicate creation

Given a user imports or creates an application  
When the company, title, or URL strongly matches an existing record  
Then RoleForge should warn that a similar application already exists  
And let the user decide whether to continue or update the existing record

## [V1B-F12] Job Description Analysis

Priority: `P0`

### [V1B-F12-S01] User extracts keywords from a job description

Given an application has a job description  
When the user runs keyword extraction  
Then RoleForge should derive a concise set of relevant keywords  
And store them on the application for later reuse

### [V1B-F12-S02] Empty descriptions do not produce fake analysis

Given the job description is empty  
When the user attempts keyword extraction  
Then RoleForge should not invent results  
And should instead return an empty or clearly unavailable state

## [V1B-F13] Relevant Evidence Retrieval

Priority: `P0`

### [V1B-F13-S01] User searches persona bullets against a role

Given an application has a linked persona with achievement bullets  
When the user searches for relevant bullets using the job description or a custom query  
Then RoleForge should rank relevant bullets  
And present the strongest matches for reuse

### [V1B-F13-S02] No bullets yields a clear empty state

Given the linked persona has no bullets  
When the user opens the relevant bullets workflow  
Then RoleForge should explain that no bullet bank exists yet  
And not present a broken or misleading result

## [V1B-F14] Grounded Resume Review

Priority: `P0`

### [V1B-F14-S01] User runs AI review against a distilled resume

Given an application has a job description  
And the linked persona has a stored resume with extracted structured profile data  
When the user runs AI review  
Then RoleForge should compare the resume evidence against the job requirements  
And return a factual gap analysis instead of generic coaching

### [V1B-F14-S02] Resume review must stay grounded in evidence

Given the AI review workflow is invoked  
When the model generates output  
Then claims should be tied only to available structured resume evidence  
And missing evidence should be labeled as missing rather than invented

### [V1B-F14-S03] Missing distilled data blocks review clearly

Given a resume file exists but no usable structured profile is available  
When the user attempts review  
Then RoleForge should not fake a review  
And should explain why grounded analysis is unavailable

## [V1B-F15] Cover Letter Drafting

Priority: `P0`

### [V1B-F15-S01] User drafts a cover letter from structured context

Given an application has a linked persona and a non-empty job description  
When the user requests a cover letter draft  
Then RoleForge should build a typed request from persona, job, resume, extracted keywords, and optional template context  
And ask the active local AI backend to draft a letter

### [V1B-F15-S02] Drafts must be truthful and role-targeted

Given the AI backend returns a draft  
When RoleForge presents it to the user  
Then the draft should prioritize truthful evidence over generic phrasing  
And use job signals intentionally rather than mechanically

### [V1B-F15-S03] Drafting should not overwrite user content on failure

Given the user already has a cover letter draft or saved content  
When generation fails due to backend or runtime issues  
Then existing user content must remain intact  
And the failure should be visible and actionable

### [V1B-F15-S04] Drafting requires meaningful inputs

Given no persona is selected or the job description is empty  
When the user attempts to draft a cover letter  
Then RoleForge should prevent the workflow from pretending to succeed  
And should direct the user to complete the missing prerequisite

### [V1B-F15-S05] Users can review, edit, save, and export drafts

Given a draft has been generated  
When the user opens draft review  
Then they should be able to inspect, edit, save a version, and export the letter  
Without losing the original local record

## [V1B-F16] AI Transparency

Priority: `P0`

### [V1B-F16-S01] User can inspect generation inputs

Given an AI-generated output exists  
When the user inspects its context  
Then RoleForge should show the persona used, resume source used, template used, job description presence, and backend used  
So the user understands what powered the output

### [V1B-F16-S02] Template influence remains inspectable

Given a template affected a generated output  
When the user reviews the draft context  
Then they should be able to tell that template instructions or tone were included  
Without needing to infer hidden system behavior

### [V1B-F16-S03] Grounding context is lightweight but visible

Given a user wants to trust AI output  
When they review the draft or analysis surface  
Then RoleForge should provide lightweight provenance visibility  
Without forcing a complex debugging workflow

## [V1B-F17] AI Backend Visibility

Priority: `P0`

### [V1B-F17-S01] User can see which AI backend is active

Given AI-powered workflow actions are visible  
When the user checks the product state  
Then RoleForge should show the current backend and availability state in human terms

### [V1B-F17-S02] Backend limitations are visible

Given the local backend is disabled, unavailable, or missing model assets  
When a user enters an AI-dependent workflow  
Then the product should explain why the action may not work  
Instead of failing silently

### [V1B-F17-S03] V1 settings stay narrow and practical

Given the user opens settings  
When they review AI configuration  
Then they should understand the active backend, active model or profile, and what features depend on local AI  
But V1 should avoid turning settings into a developer console

## [V1B-F18] Application Attachments

Priority: `P0`

### [V1B-F18-S01] User adds files to an application package

Given an application exists  
When the user attaches a tailored resume, saved cover letter, job export, or supporting file  
Then RoleForge should store that file as application-scoped data

### [V1B-F18-S02] Application attachments remain distinct from persona assets

Given the product stores both persona resumes and application files  
When the user interacts with either surface  
Then RoleForge should clearly distinguish reusable persona assets from job-specific application attachments

### [V1B-F18-S03] Application attachments persist and delete safely

Given an attachment has been added  
When the user closes and reopens the app  
Then the attachment should remain available  
And when deleted it should be removed safely without corrupting unrelated records

## [V1B-F19] Notes And Timeline Metadata

Priority: `P0`

### [V1B-F19-S01] User stores important workflow notes on an application

Given an application is active  
When the user adds recruiter notes, interview notes, compensation notes, deadlines, or general workflow notes  
Then RoleForge should persist those notes as part of the application record

### [V1B-F19-S02] Timeline metadata is captured for key workflow events

Given an application moves through meaningful stages  
When the record is created, applied, advanced to interview, or closed  
Then RoleForge should preserve timestamped metadata needed for responsible tracking and future analytics

### [V1B-F19-S03] Notes remain easy to update during repeated use

Given a user returns to an active application later in the week  
When they update notes or timeline-related context  
Then the product should support quick continuation instead of forcing re-entry from scratch

## [V1B-F20] Validation And Empty States

Priority: `P0`

### [V1B-F20-S01] Placeholder data should not feel final

Given an application or persona still contains placeholder values  
When the user is preparing to run downstream workflows  
Then RoleForge should surface validation or guidance that indicates the record is incomplete

### [V1B-F20-S02] Empty states should explain the next action

Given a user opens a workflow area with no relevant data yet  
When the screen has nothing meaningful to display  
Then the empty state should explain what the user needs to do next

### [V1B-F20-S03] Validation should be assistive, not punitive

Given the user has partially complete data  
When they continue through the workflow  
Then RoleForge should guide them toward a stronger record  
Without blocking normal progress unnecessarily

## [V1B-F21] Safe Recovery

Priority: `P0`

### [V1B-F21-S01] Archive is reversible

Given a user archives a persona or application  
When they later decide it is still relevant  
Then they should be able to restore it without reconstructing the record

### [V1B-F21-S02] Destructive delete actions require confirmation where appropriate

Given a user attempts to permanently delete important workflow data  
When the action would remove meaningful work  
Then RoleForge should require explicit confirmation before completing the delete

### [V1B-F21-S03] Accidental destructive actions do not silently destroy important work

Given a user is moving quickly through the product  
When they take a destructive action by mistake  
Then the product should provide friction or recovery appropriate to the risk  
And avoid silent permanent loss during normal use

### [V1B-F21-S04] Saved drafts remain recoverable

Given the user previously saved cover letter versions or attached important files  
When they revisit the application  
Then those saved materials should remain accessible unless intentionally deleted

## [V1B-F22] Failure Handling

Priority: `P0`

### [V1B-F22-S01] AI failures are visible and actionable

Given an AI-driven workflow fails  
When the user sees the result  
Then RoleForge should show a clear failure message  
And preserve the rest of the workflow state

### [V1B-F22-S02] Import failures preserve manual progress

Given a job import fails  
When the user falls back to manual entry  
Then RoleForge should preserve the URL or partial context where possible  
So the failure does not force the user to start over

### [V1B-F22-S03] Local workflow should remain usable without AI success

Given local AI is unavailable or underperforming  
When the user continues working  
Then the core application workflow should remain usable for manual tracking, editing, organization, and export

## [V1B-F23] Export And Portability

Priority: `P0`

### [V1B-F23-S01] User exports generated or tailored documents

Given the user has prepared a cover letter or other tailored application materials  
When they choose to export  
Then RoleForge should create an external file suitable for use outside the app

### [V1B-F23-S02] Export location is easy to understand

Given a document has been exported  
When the export completes  
Then the product should make it easy for the user to locate the exported file

### [V1B-F23-S03] Exports do not mutate internal records

Given the user exports a document  
When the export finishes  
Then the internal application record should remain unchanged  
Unless the user explicitly saves new in-app edits

## [V1B-F24] Performance And Responsiveness

Priority: `P0`

### [V1B-F24-S01] Core navigation feels responsive

Given the user moves between sidebar sections, lists, and detail views  
When they navigate through the product  
Then the interface should feel responsive for normal-use data volumes

### [V1B-F24-S02] Long AI tasks show working state

Given an AI-driven operation takes noticeable time  
When the task is in progress  
Then RoleForge should show a clear working state  
So the user knows the app is processing intentionally

### [V1B-F24-S03] App does not freeze during local processing

Given local AI or parsing work is running  
When the user remains in the product  
Then the app should avoid feeling frozen or hung during normal processing

## 6. P1 - Strongly Recommended

## [V1B-F25] Provenance Visibility

Priority: `P1`

### [V1B-F25-S01] User can review why a draft looks the way it does

Given a draft or grounded analysis exists  
When the user wants more trust context  
Then RoleForge should expose concise provenance such as template usage, evidence sources, and rationale  
Without turning V1 into a full tracing product

## [V1B-F26] Pipeline Continuation

Priority: `P1`

### [V1B-F26-S01] User returns to unfinished work quickly

Given the user leaves the app with active drafts or incomplete applications  
When they return later  
Then RoleForge should make it easy to find and continue in-progress work

### [V1B-F26-S02] User reviews active pipeline weekly

Given a user manages multiple live applications  
When they open RoleForge during the week  
Then the product should make it easy to review active opportunities, statuses, notes, and next actions

## [V1B-F27] Repeat-Use Retention

Priority: `P1`

### [V1B-F27-S01] User reuses templates across related applications

Given the user is applying repeatedly in the same role lane  
When they create new applications  
Then templates should reduce repeated setup and encourage continued product use

### [V1B-F27-S02] User organizes new opportunities as they appear

Given the user finds another interesting role  
When they return to RoleForge  
Then adding that opportunity should feel easier than managing it externally

### [V1B-F27-S03] User tracks momentum over time

Given the user has multiple active and closed applications  
When they revisit the product weekly  
Then notes, statuses, and timeline signals should help them understand progress without reconstructing history manually

## 7. P2 - Nice To Have

## [V1B-F28] Advanced Filtering

Priority: `P2`

### [V1B-F28-S01] User wants richer list slicing

Given a larger pipeline of opportunities exists  
When the user wants finer-grained filtering beyond core V1 needs  
Then RoleForge may support more advanced combinations later  
But these capabilities can slip without weakening the V1 core workflow

## [V1B-F29] Minor UX Enhancements

Priority: `P2`

### [V1B-F29-S01] Secondary polish features slip without breaking V1

Given a UX enhancement improves convenience but not trust or workflow completion  
When scope tradeoffs are required  
Then those enhancements may defer to a later release  
Without compromising V1's launch quality

## 8. Weekly Return Behaviors

## [V1B-F30] Why Users Return Weekly

Priority: `P1`

### [V1B-F30-S01] User reviews the active pipeline

Given multiple applications are in motion  
When the user opens RoleForge for weekly review  
Then they should be able to understand what is active, stalled, applied, or closed

### [V1B-F30-S02] User continues unfinished drafts

Given the user previously generated or saved draft materials  
When they return later  
Then those materials should be easy to reopen and continue

### [V1B-F30-S03] User reuses templates instead of starting from scratch

Given the user is applying to similar roles  
When they create or update another application  
Then template reuse should make the product meaningfully faster than repeating the work manually

### [V1B-F30-S04] User prepares for the next stage of a process

Given an application advances toward interviews or later-stage coordination  
When the user revisits notes and prior materials  
Then the product should help them continue with context intact

### [V1B-F30-S05] User records momentum as the search evolves

Given a job search unfolds over time  
When the user updates statuses, notes, and attachments  
Then RoleForge should become the durable place where momentum is organized

## 9. V1 Definition Of Done

## [V1B-F31] Launch Readiness

Priority: `P0`

### [V1B-F31-S01] Full in-app application workflow is possible

Given V1 is complete  
When a user manages a real application from intake through package preparation  
Then they should be able to stay inside RoleForge for the core workflow

### [V1B-F31-S02] Templates reduce repeated work

Given a user applies to multiple roles in the same lane  
When they reuse templates and saved assets  
Then the product should reduce repetitive setup and drafting friction

### [V1B-F31-S03] V1 feels cohesive instead of fragmented

Given the product is used end to end  
When a user moves between personas, applications, templates, AI workflows, and assets  
Then the experience should feel like one operating system rather than a collection of disconnected tools

### [V1B-F31-S04] Quality behaviors are met before launch

Given the product is considered for V1 release  
When launch readiness is evaluated  
Then the P0 behaviors and V1 quality bar should be satisfied  
Before P1 or P2 polish is treated as release-critical
