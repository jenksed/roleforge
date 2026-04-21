# V1 Implementation Plan

> See [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V1/BDD.md) for the behavior contract, [PROJECT_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/PROJECT_PLAN.md) for current execution priorities, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for ID usage.

## V1I-01 Purpose

This document translates the V1 behavior contract into implementation slices.

It is intentionally status-aware:

- completed foundations should be retained and hardened
- in-progress work should be finished rather than re-planned
- new work should map directly to behavior IDs

## V1I-02 Already Implemented Foundations

### V1I-02-A Local app base

Status:
Completed foundation

Implements:
`V1B-F02-S01`, `V1B-F02-S02`, `V1B-F02-S03`

Included:

- local snapshot persistence
- local-first app model ownership
- basic restart durability

### V1I-02-B Persona and application management

Status:
Completed foundation

Implements:
`V1B-F03`, `V1B-F04`, `V1B-F05`

Included:

- persona create/edit/archive flows
- application create/edit/status/archive flows
- persona resume asset handling for supported file types

### V1I-02-C AI-assisted workflow baseline

Status:
Completed foundation

Implements:
`V1B-F12`, `V1B-F13`, `V1B-F14`, `V1B-F15`

Included:

- keyword extraction
- semantic bullet search
- grounded resume review path
- cover letter drafting, review, saved versions, and export baseline

### V1I-02-D Templates Completion

Status:
Completed foundation

Implements:
`V1B-F07`, `V1B-F08`, `V1B-F16-S02`, `V1B-F20-S02`

Included:

- unified template model and local persistence
- template duplication and safe deletion
- non-destructive template application with impact preview
- template influence visibility in drafting context
- deterministic coverage for duplication and application safety

### V1I-02-E Job Import End-To-End

Status:
Completed foundation

Implements:
`V1B-F09`, `V1B-F10`, `V1B-F11`, `V1B-F22-S02`

Included:

- Greenhouse, Indeed, and LinkedIn parser verification via smoke tests
- review-before-commit flow with field confidence states
- duplicate prevention for company, title, and link matches
- provider-specific failure handling and manual fallback with preserved URLs

### V1I-02-F Application Attachments

Status:
Completed foundation

Implements:
`V1B-F18`, `V1B-F21-S04`, `V1B-F23-S01`

Included:

- application-scoped file storage separate from persona assets
- attachment import, metadata persistence, and safe deletion
- deterministic coverage for metadata durability and file removal

### V1I-02-G First-Run, Trust, and Timeline Metadata

Status:
Completed foundation

Implements:
`V1B-F01`, `V1B-F17`, `V1B-F19-S02`, `V1B-F20`, `V1B-F21`, `V1B-F22`, `V1B-F24`

Included:

- intentional first-run guidance for empty dashboard and lists
- settings-backed AI backend visibility and limitations summary
- automatic timeline metadata capture for status transitions
- assistive validation for placeholder records and incomplete workflows
- responsiveness verified across core navigation and processing tasks

## V1I-03 Launch Hardening

Remaining work:

- Final manual QA evidence gathering for edge-case recovery
- Final launch readiness review against checklist

## V1I-04 Build Order (Completed)

Why this sequence:

- finish what is partially built before adding breadth
- keep hardening the already-live import paths before expanding the final provider
- validate durability now that attachments and export baselines exist
- treat trust and launch polish as product work, not leftovers

## V1I-05 Test Priorities

### V1I-05-A P0 automated or deterministic tests

- template persistence and duplication
  Refs: `V1B-F07-S03`, `V1B-F07-S04`
- non-destructive template application
  Refs: `V1B-F08-S04`
- provider detection and Greenhouse parser fixtures
  Refs: `V1B-F09-S01`, `V1B-F09-S03`
- LinkedIn parser fixtures and weak-import assessment
  Refs: `V1B-F09-S03`, `V1B-F10`
  Status: covered by `linkedInParserExtractsNormalizedPostingFromStructuredData`, `linkedInParserFlagsWeakDescriptionsForReview`
- import failure recovery state and preserved-link fallback copy
  Refs: `V1B-F09-S04`, `V1B-F09-S05`, `V1B-F22-S02`
  Status: covered by `importFailureStateExplainsUnsupportedSourcesAndPreservesManualFallback`, `importFailureStateExplainsBlockedProviderFailures`, `importFailureStateKeepsProviderContextForGenericFailures`
- import review state transitions and duplicate warning logic
  Refs: `V1B-F10`, `V1B-F11`
- persistence round-trip for personas, applications, templates, and timeline metadata
  Refs: `V1B-F02-S01`, `V1B-F02-S03`, `V1B-F19-S02`
  Status: covered by `snapshotRoundTripPreservesTemplatesApplicationsAndTimelineMetadata`
- archive, restore, and delete safety for personas and applications
  Refs: `V1B-F03-S03`, `V1B-F05-S03`, `V1B-F21-S01`, `V1B-F21-S03`
  Status: covered by `personaArchiveRestoreDeleteAndResumeImportBehaveSafely`, `applicationArchiveRestoreDeleteAndImportRefreshPersistAcrossReload`
- resume import durability when extraction is weak or empty
  Refs: `V1B-F04-S03`
  Status: covered by `resumeImportKeepsStoredFileWhenExtractionFails`
- attachment import persistence and safe deletion
  Refs: `V1B-F18-S03`, `V1B-F21-S04`
  Status: covered by `applicationAttachmentImportPersistsAcrossReloadAndDeletesStoredFile`, `applicationArchiveRestoreDeleteAndImportRefreshPersistAcrossReload`
- export does not mutate internal records
  Refs: `V1B-F23-S03`
- placeholder validation and empty-state logic where state-driven
  Refs: `V1B-F20`

### V1I-05-B Manual QA focus

- first-run flow from empty app to first useful state
  Refs: `V1B-F01`
- end-to-end draft generation with and without local AI availability
  Refs: `V1B-F15`, `V1B-F17`, `V1B-F22`
- export behavior and file discoverability
  Refs: `V1B-F23`
- responsiveness during parsing and AI tasks
  Refs: `V1B-F24`

## V1I-06 Risks And Mitigations

### V1I-06-R01 Import becomes a scraping rabbit hole

Mitigation:

- stabilize Greenhouse and Indeed first
- preserve clear manual fallback
- treat Indeed and LinkedIn expansion as secondary to trust quality

### V1I-06-R02 Launch docs drift away from real app state

Mitigation:

- use BDD IDs in plan and implementation work
- distinguish completed foundation from remaining launch work
- update `README.md` and `PROJECT_PLAN.md` when status changes materially

### V1I-06-R03 Attachments complicate the model too early

Mitigation:

- keep V1 attachment metadata narrow
- defer previews and advanced organization
- prefer simple local durability over rich file UX

## V1I-07 Launch Success Criteria

V1 implementation is successful when:

- the shipped app satisfies the `P0` behavior set in `docs/versions/V1/BDD.md`
- completed foundation work is preserved and hardened rather than replaced
- the remaining implementation slices are visibly smaller than the already-shipped foundation
- the product feels cohesive, recoverable, and trustworthy in normal use
