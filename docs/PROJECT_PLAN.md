# RoleForge Project Plan

> See [docs/ROADMAP.md](/Users/joshuajenks/Projects/RoleForge/docs/ROADMAP.md) for long-term direction, [docs/versions/V1/BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V1/BDD.md) for the V1 behavior contract, and [docs/REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for cross-document references.

## PLAN-01 Current Product State

RoleForge already has a meaningful local-first macOS foundation:

- local-first app shell and persistence base
- persona management with multiple professional lanes
- application tracking with statuses and notes
- persona resume ingestion for `TXT`, `.doc`, and `PDF`
- keyword extraction and semantic bullet retrieval
- grounded resume review scaffolding
- cover letter drafting, review, saved versions, and export scaffolding
- templates data model, persistence, and first-pass UI
- Greenhouse/Indeed import scaffolding, provider detection, and parsing infrastructure

The product is no longer a prototype. The remaining V1 problem is workflow completeness, trust polish, and durable execution against the behavior contract.

## PLAN-02 Current Milestone

## V1 Execution Phase - Application OS

Milestone objective:

Complete the in-app workflow so users can run an application process inside RoleForge without relying on scattered external tools.

Primary contract references:

- `V1B-F01` first run experience
- `V1B-F02` local-first persistence
- `V1B-F07` templates library
- `V1B-F08` template application
- `V1B-F09` URL job import
- `V1B-F10` import confidence and review
- `V1B-F15` cover letter drafting
- `V1B-F18` application attachments
- `V1B-F20` validation and empty states
- `V1B-F21` safe recovery
- `V1B-F22` failure handling
- `V1B-F24` performance and responsiveness
- `V1B-F31` launch readiness

## PLAN-03 What Is Already Done

These areas are materially in place and should be treated as completed foundations:

- `PLAN-03-A` local-first app structure and snapshot persistence
  Refs: `V1B-F02-S01`, `V1B-F02-S03`
- `PLAN-03-B` persona creation, editing, archive/restore, and resume asset storage
  Refs: `V1B-F03`, `V1B-F04`
- `PLAN-03-C` application records, status tracking, notes, and archive/restore behavior
  Refs: `V1B-F05`, `V1B-F19-S01`
- `PLAN-03-D` keyword extraction, semantic bullet matching, and grounded resume review
  Refs: `V1B-F12`, `V1B-F13`, `V1B-F14`
- `PLAN-03-E` cover letter draft generation path, review flow, saved versions, and export
  Refs: `V1B-F15`, `V1B-F23-S01`, `V1B-F23-S03`
- `PLAN-03-F` templates model, persistence, duplication, and safe application
  Refs: `V1B-F07`, `V1B-F08`
- `PLAN-03-G` job import end-to-end for Greenhouse, Indeed, and LinkedIn
  Refs: `V1B-F09`, `V1B-F10`, `V1B-F11`
- `PLAN-03-H` application attachments, safe deletion, and timeline metadata capture
  Refs: `V1B-F18`, `V1B-F19-S02`, `V1B-F21-S04`
- `PLAN-03-I` first-run guidance, AI backend visibility, and failure handling
  Refs: `V1B-F01`, `V1B-F17`, `V1B-F22`

## PLAN-04 Launch Hardening (Active)

The product is now foundationally complete for V1. Current work focuses on final validation and shipping.

### PLAN-04-A Final QA Verification

Status:
Active

Refs:
`V1B-F31`, `QA-03`

Work:
- record final manual QA evidence for interaction-heavy workflows
- execute the final release checklist review
- generate the shipping-state smoke report

## PLAN-05 Build Order

1. `PLAN-05-01` Finish templates completion and trust polish.
   Refs: `V1B-F07`, `V1B-F08`, `V1B-F16-S02`
2. `PLAN-05-02` Harden supported import providers and finish provider QA.
  Refs: `V1B-F09-S01`, `V1B-F10`, `V1B-F11`
3. `PLAN-05-03` Validate attachments, persistence, and safe deletion durability.
   Refs: `V1B-F18`, `V1B-F21-S04`
4. `PLAN-05-04` Finish first-run, settings, validation, and failure-handling QA.
   Refs: `V1B-F01`, `V1B-F17`, `V1B-F20`, `V1B-F22`
5. `PLAN-05-05` Validate timeline metadata and finish launch-readiness hardening.
   Refs: `V1B-F19-S02`, `V1B-F31`

Why this order:

- the templates baseline exists and should be finished, not restarted
- import hardening is still the largest missing workflow step for real V1 completion
- durability validation matters now that attachments and timeline metadata exist
- workflow polish now leans more on QA evidence than new surface area
- launch hardening should close against the BDD, not intuition

## PLAN-06 Engineering Priorities

- local-first persistence reliability
- migration safety for evolving snapshots
- clean boundaries around import, AI, and persistence
- maintainable SwiftUI list-detail workflows
- clear and testable import confidence states
- application attachment storage that stays simple
- responsiveness during local parsing and AI work
- testability against the behavior contract

## PLAN-07 Product Priorities

- reduce time to reach first useful state
- keep users inside RoleForge for the full application workflow
- increase trust through transparency and grounded outputs
- reduce repeated work through templates and saved materials
- make recovery from mistakes easy
- make repeat weekly use feel natural

## PLAN-08 Current Risks

- `PLAN-08-R01` import quality degrades as provider markup changes
- `PLAN-08-R02` incomplete trust behaviors make working features feel unsafe
- `PLAN-08-R03` attachment work can complicate the data model quickly
- `PLAN-08-R04` local model quality or setup confusion weakens perceived product quality
- `PLAN-08-R05` scope drift toward future intelligence slows V1 completion

## PLAN-09 Blockers And Open Decisions

- `PLAN-09-D01` final attachment directory and metadata shape
- `PLAN-09-D02` import review UX for create-new versus update-existing
- `PLAN-09-D03` what minimum confidence threshold should trigger review warnings
- `PLAN-09-D04` how much provenance visibility V1 should expose by default
- `PLAN-09-D05` how timeline metadata should be stored without overcomplicating the model

## PLAN-10 Technical Debt

- template behavior needs stronger transparency and guardrails
- supported import providers still need real-world QA hardening and blocked-fetch validation
- timeline metadata and attachments still need restart-durability validation in the live app
- first-run behavior still needs manual empty-app QA evidence
- release-readiness evidence is still thin across the P0 matrix

## PLAN-11 Definition Of Done

V1 is complete when:

- a user can create or import a job and manage the core application workflow inside RoleForge
- templates materially reduce repeated work
- import works reliably enough on supported sources with review before low-trust commits
- application materials and attachments stay organized and recoverable
- AI failures and import failures are understandable and non-destructive
- first-run, empty-state, and validation behaviors feel intentional
- the shipped product satisfies the `P0` behavior set in `docs/versions/V1/BDD.md`

## PLAN-12 Immediate Next Build

Finish the remaining launch blockers in the existing shipped surfaces, then close the release gate.

Immediate target:

- validate first-run, import, attachment, persistence, settings, and timeline behavior against restart durability
- gather manual QA evidence for first-run, import recovery, responsiveness, and export discoverability
- close any user-visible hardening gaps found during the manual QA pass

After that:

- finish any remaining provider hardening and import edge-case handling surfaced by QA
- run `V1B-F31` against the release checklist with explicit pass/fail evidence

## PLAN-13 References

- [ROADMAP.md](/Users/joshuajenks/Projects/RoleForge/docs/ROADMAP.md)
- [versions/V1/BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V1/BDD.md)
- [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md)
- [versions/V1/IMPLEMENTATION_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V1/IMPLEMENTATION_PLAN.md)
- [JOB_IMPORT_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/JOB_IMPORT_PLAN.md)
- [COVER_LETTER_AI_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/COVER_LETTER_AI_PLAN.md)
- [LOCAL_MODEL_STRATEGY.md](/Users/joshuajenks/Projects/RoleForge/docs/LOCAL_MODEL_STRATEGY.md)
