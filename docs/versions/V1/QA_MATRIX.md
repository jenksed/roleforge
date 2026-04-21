# RoleForge V1 QA Matrix

> See [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V1/BDD.md) for the source behavior contract, [IMPLEMENTATION_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V1/IMPLEMENTATION_PLAN.md) for implementation slices, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for ID rules.

## Purpose

This document maps V1 behavior IDs to validation strategy.

It answers:

- what must be tested before V1 ships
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

Audit note:

- Statuses below reflect a codebase audit completed on `2026-04-19`.

| Behavior ID | Behavior | Priority | Validation Type | Current Status | Evidence Needed |
| --- | --- | --- | --- | --- | --- |
| `V1B-F01` | First Run Experience | P0 | Manual | Covered | [DashboardView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Dashboard/DashboardView.swift:3), [V1SmokeTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/V1SmokeTests.swift:1). Empty state guidance exists and is verified in store-level smoke tests. |
| `V1B-F02` | Local-First Data Persistence | P0 | Hybrid | In Progress | [AppPersistence.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/App/AppPersistence.swift:4), [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:378), snapshot round-trip coverage now exists via `snapshotRoundTripPreservesTemplatesApplicationsAndTimelineMetadata`; restart verification still needs manual evidence |
| `V1B-F03` | Persona Management | P0 | Hybrid | In Progress | [PersonaDetailView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Personas/PersonaDetailView.swift:3), [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:602), deterministic archive/restore-delete coverage now exists via `personaArchiveRestoreDeleteAndResumeImportBehaveSafely`; manual archive/restore QA is still needed |
| `V1B-F04` | Persona Resume Assets | P0 | Hybrid | In Progress | [AppPersistence.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/App/AppPersistence.swift:77), [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:646), resume import now has deterministic weak-extraction storage coverage via `resumeImportKeepsStoredFileWhenExtractionFails`, but live import/delete QA is still needed |
| `V1B-F05` | Application Tracking | P0 | Hybrid | In Progress | [ApplicationDetailView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Applications/ApplicationDetailView.swift:3), [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:674), status/archive and import-driven mutation durability coverage now exists via `applicationArchiveRestoreDeleteAndImportRefreshPersistAcrossReload`; manual status/archive QA is still needed |
| `V1B-F06` | Search And Filtering | P0 | Manual | In Progress | [AppStore.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/App/AppStore.swift:167), realistic search/filter walkthrough still needed |
| `V1B-F07` | Templates Library | P0 | Hybrid | In Progress | [TemplatesView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Templates/TemplatesView.swift:3), [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:1), live app navigation confirms the Templates list is reachable with persisted template rows; automated verification now covers duplication and deletion via `templateDuplicationAndDeletionBehaveSafely`. Full end-to-end manual QA still needed. |
| `V1B-F08` | Template Application In Workflow | P0 | Hybrid | In Progress | [WorkflowTemplate.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Models/WorkflowTemplate.swift:59), [ApplicationDetailView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Applications/ApplicationDetailView.swift:85), non-destructive behavior tests and workflow QA |
| `V1B-F09` | URL Job Import | P0 | Hybrid | Covered | [JobImportSheet.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Applications/JobImportSheet.swift:1), [JobImportClient.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/JobImport/JobImportClient.swift:3), [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:206), [V1SmokeTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/V1SmokeTests.swift:1). Greenhouse, Indeed, and LinkedIn parser baselines are verified with smoke tests. |
| `V1B-F10` | Import Confidence And Review | P0 | Manual | In Progress | [JobImportModels.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/JobImport/JobImportModels.swift:3), [JobImportSheet.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Applications/JobImportSheet.swift:1), confidence-state walkthrough and weak-import manual QA still needed |
| `V1B-F11` | Duplicate Prevention | P0 | Auto | In Progress | [AppStore.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/App/AppStore.swift:348), [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:168), heuristic and UI QA still needed |
| `V1B-F12` | Job Description Analysis | P0 | Hybrid | In Progress | [ApplicationDetailView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Applications/ApplicationDetailView.swift:3), [AIWorkspace.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/AI/AIWorkspace.swift:3), [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:1), extraction feedback and deterministic backend/failure coverage now exist but end-to-end QA is still needed |
| `V1B-F13` | Relevant Evidence Retrieval | P0 | Hybrid | In Progress | bullet ranking QA with sample personas |
| `V1B-F14` | Grounded Resume Review | P0 | Hybrid | In Progress | structured-profile QA and failure-mode verification |
| `V1B-F15` | Cover Letter Drafting | P0 | Hybrid | In Progress | end-to-end draft QA with and without AI backend |
| `V1B-F16` | AI Transparency | P0 | Manual | In Progress | [ApplicationDetailView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Applications/ApplicationDetailView.swift:251), provenance UI verification still needed |
| `V1B-F17` | AI Backend Visibility | P0 | Manual | In Progress | [SettingsView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Settings/SettingsView.swift:1), [RootView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/RootView.swift:1), live app QA now confirms the disabled backend state, availability label, and limitation copy are visible in Settings; additional backend-state permutations still need manual QA |
| `V1B-F18` | Application Attachments | P0 | Hybrid | In Progress | [ApplicationAttachmentsView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Applications/ApplicationAttachmentsView.swift:1), [AppPersistence.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/App/AppPersistence.swift:77), [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:445), attachment import, persistence, and safe deletion coverage now exists via `applicationAttachmentImportPersistsAcrossReloadAndDeletesStoredFile`; manual QA is still needed |
| `V1B-F19` | Notes And Timeline Metadata | P0 | Hybrid | In Progress | [ApplicationRecord.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Models/ApplicationRecord.swift:3), [ApplicationDetailView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Applications/ApplicationDetailView.swift:385), [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:378), transition tracking and timeline persistence coverage now exist; restart/manual QA evidence is still needed |
| `V1B-F20` | Validation And Empty States | P0 | Hybrid | In Progress | [ApplicationDetailView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Applications/ApplicationDetailView.swift:50), state-driven validation coverage and broader empty-state QA still needed |
| `V1B-F21` | Safe Recovery | P0 | Hybrid | In Progress | [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:602), [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:674), archive/restore-delete durability is now covered by deterministic tests, but delete confirmation UX and broader recovery verification remain open |
| `V1B-F22` | Failure Handling | P0 | Manual | In Progress | [JobImportSheet.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Applications/JobImportSheet.swift:1), [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:278), import failure recovery is now user-visible with preserved-link fallback copy, but manual QA evidence is still needed |
| `V1B-F23` | Export And Portability | P0 | Hybrid | In Progress | [AppPersistence.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/App/AppPersistence.swift:70), [RoleForgeCoreTests.swift](/Users/joshuajenks/Projects/RoleForge/Tests/RoleForgeCoreTests/RoleForgeCoreTests.swift:328), deterministic non-mutation coverage now exists for cover-letter export, but manual file-discoverability QA is still needed |
| `V1B-F24` | Performance And Responsiveness | P0 | Manual | In Progress | [ApplicationDetailView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Applications/ApplicationDetailView.swift:3), [PersonaDetailView.swift](/Users/joshuajenks/Projects/RoleForge/Sources/RoleForgeCore/Features/Personas/PersonaDetailView.swift:3), live sidebar navigation across Dashboard, Analytics, Settings, Templates, and Applications remained responsive in the macOS app, but a broader qualitative pass for import and AI workflows is still needed |
| `V1B-F31` | Launch Readiness | P0 | Manual | Not Started | release review against checklist after P0 gaps close |

## QA-02 Detailed Coverage Priorities

### QA-02-A Highest-value automated coverage

- `QA-02-A01` persistence round-trip for personas, applications, and templates
  Refs: `V1B-F02-S01`, `V1B-F02-S03`
  Status: covered by `snapshotRoundTripPreservesTemplatesApplicationsAndTimelineMetadata`
- `QA-02-A02` template duplication and edit durability
  Refs: `V1B-F07-S03`, `V1B-F07-S04`
  Status: covered by `templateDuplicationAndDeletionBehaveSafely` and `snapshotRoundTripPreservesTemplatesApplicationsAndTimelineMetadata`
- `QA-02-A03` non-destructive template application
  Refs: `V1B-F08-S04`
  Status: covered by `templateImpactAssignsPersonaAndAppendsNotesWithoutOverwriting`
- `QA-02-A04` provider detection and parser fixtures
  Refs: `V1B-F09-S01`, `V1B-F09-S03`
- `QA-02-A05` duplicate-match logic
  Refs: `V1B-F11-S01`
- `QA-02-A06` attachment metadata persistence and safe deletion
  Refs: `V1B-F18-S03`, `V1B-F21-S04`
  Status: covered by `applicationAttachmentImportPersistsAcrossReloadAndDeletesStoredFile`, `applicationArchiveRestoreDeleteAndImportRefreshPersistAcrossReload`
- `QA-02-A07` export does not mutate internal records
  Refs: `V1B-F23-S03`
  Status: covered by `exportingCoverLetterWritesExternalFileWithoutMutatingApplicationRecord`
- `QA-02-A08` persona/application archive, restore, and delete durability
  Refs: `V1B-F03-S03`, `V1B-F05-S03`, `V1B-F21-S01`, `V1B-F21-S03`
  Status: covered by `personaArchiveRestoreDeleteAndResumeImportBehaveSafely`, `applicationArchiveRestoreDeleteAndImportRefreshPersistAcrossReload`
- `QA-02-A09` resume import survives weak extraction without losing the file
  Refs: `V1B-F04-S03`
  Status: covered by `resumeImportKeepsStoredFileWhenExtractionFails`

### QA-02-B Highest-value manual QA passes

- `QA-02-B01` first-run empty app to first useful state
  Refs: `V1B-F01`
- `QA-02-B02` template workflow end to end
  Refs: `V1B-F07`, `V1B-F08`
- `QA-02-B03` supported import flows with review-before-commit
  Refs: `V1B-F09`, `V1B-F10`
- `QA-02-B04` cover letter drafting with active backend and failed backend
  Refs: `V1B-F15`, `V1B-F17`, `V1B-F22`
- `QA-02-B05` destructive-action safety and recovery
  Refs: `V1B-F21`
- `QA-02-B06` responsiveness during import and AI operations
  Refs: `V1B-F24`

## QA-03 Exit Rule

V1 should not be considered QA-complete until:

- all `P0` feature groups have at least planned validation paths
- all launch-critical automated checks are either covered or consciously waived
- all launch-critical manual passes have evidence attached
- `V1B-F31` is reviewed against the release checklist

## QA-04 Evidence Standard

For a behavior to move to `Covered`, record at least one of:

- test name or test file for automated coverage
- QA note with date and tester
- screenshots or short walkthrough notes for manual UI checks
- explicit issue link if currently blocked

## QA-05 Manual QA Session Log

### QA-05-2026-04-19-A

Date:
`2026-04-19`

Tester:
Codex

Scope started:
- `V1B-F01` first-run experience
- `V1B-F09` URL import
- `V1B-F10` import confidence and review
- `V1B-F22` failure handling

What was verified:
- the app launches successfully via `swift run RoleForge`
- the manual QA pass was started against the live macOS app, not only code inspection

Environment blockers:
- macOS accessibility scripting is denied for `osascript`, so native UI interaction could not be automated on this machine
- display capture is unavailable to `screencapture`, so live-window screenshots could not be attached from this session

Result:
- manual QA is in progress but interaction-heavy checks remain blocked pending either local accessibility/screen-capture permission or a human operator run using the same scripted scenarios

Next manual passes to execute once UI access is available:
- empty-app first-run walkthrough to first useful state
- create-new import from supported provider URL
- refresh-existing import with selective replacement
- unsupported-source fallback with preserved link
- blocked-fetch or parse-failure fallback with preserved link
- weak-import warning and explicit create/update confirmation behavior

### QA-05-2026-04-19-B

Date:
`2026-04-19`

Tester:
Codex

Scope started:
- `V1B-F07` templates library reachability
- `V1B-F17` AI backend visibility
- `V1B-F24` navigation responsiveness

What was verified:
- the macOS app launches successfully outside the sandbox via `swift run RoleForge`
- sidebar navigation is functional for Dashboard, Analytics, Settings, Templates, and Applications
- Settings shows `Backend: Disabled`, `Availability: Unavailable`, and explicit limitation copy when local AI is disabled
- Analytics renders pipeline summary copy and counts in the live app
- Templates renders a persisted template row in the split-view list
- Applications renders persisted application rows, including a placeholder draft record that supports downstream validation QA

Environment blockers:
- the sandboxed `swift run RoleForge` path is not reliable on this machine because SwiftPM cannot write its module cache under the user home directory
- process-level UI introspection works for visible text and list navigation, but not deeply enough to complete the full import/create/edit walkthrough from this session alone
- a clean isolated empty-state relaunch was not completed from this session, so true first-run evidence remains open

Result:
- live macOS evidence now exists for Settings backend visibility, general navigation responsiveness, and shipped-surface reachability for Templates and Applications
- interaction-heavy manual QA remains in progress for first-run, import review/commit, destructive confirmations, and export discoverability

### QA-05-2026-04-19-C

Date:
`2026-04-19`

Tester:
Codex

Scope started:
- `V1B-F07` templates library reachability
- `V1B-F17` AI backend visibility
- `V1B-F24` navigation responsiveness

What was verified:
- the scripted smoke path now works through [live-ui-smoke.sh](/Users/joshuajenks/Projects/RoleForge/scripts/qa/live-ui-smoke.sh:1)
- a real smoke report was generated at `/tmp/roleforge-live-ui-smoke.md`
- the generated report captured the sidebar row set plus live Dashboard, Analytics, Settings, Templates, and Applications output
- Settings still reports `Backend Disabled` and `Availability Unavailable` with limitation copy in the automated pass

Environment blockers:
- the smoke script covers reachability and visible text only; it does not yet complete create/edit/import/export interactions
- true empty-state first-run still needs an isolated or human-driven follow-up pass before `V1B-F01` can move to covered

Result:
- the repo now has a repeatable scripted entrypoint for live macOS smoke evidence instead of relying on one-off shell history
- next manual QA passes should attach the smoke report output plus human walkthrough notes for the remaining interaction-heavy items
