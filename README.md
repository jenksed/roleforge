# RoleForge

RoleForge is a local-first native macOS application for managing career personas, applications, and evidence-grounded AI workflows.

The product already includes a working local-first app, persona management, application tracking, resume ingestion, grounded review workflows, cover letter draft/review/export scaffolding, template persistence and UI, and local AI scaffolding. The current gap is workflow completeness: users can do meaningful work in the app today, but they still have to leave the app for too many repetitive steps.

## Current Focus

RoleForge is in `V1 - Application OS`.

Current milestone objective:

Complete the in-app workflow so users can run an application process inside RoleForge without relying on scattered external tools.

This phase is about workflow completion, not deeper intelligence. The near-term goal is a cohesive application workspace for intake, structure, drafting inputs, file organization, and failure recovery.

## Current State

Already in place:

- local-first app and snapshot persistence
- personas, applications, statuses, and notes
- persona resume assets for `TXT`, `.doc`, and `PDF`
- keyword extraction, bullet retrieval, and grounded review scaffolding
- cover letter drafting, saved versions, and export baseline
- templates model, persistence, and first-pass UI
- Greenhouse-, Indeed-, and LinkedIn-backed URL import review flow with duplicate warning and manual fallback baseline
- application-scoped attachment storage and management baseline
- settings-backed AI visibility and timeline metadata baseline
- guided empty-app first-run baseline
- explicit working-state feedback for long-running AI tasks and deterministic non-mutating export coverage
- deterministic recovery and durability coverage for archive/restore, import-driven mutation persistence, attachment deletion, and weak resume extraction storage

Still needed for V1:

- broader import hardening against real-world edge cases and provider-specific fetch failures
- attachment durability validation and tighter workflow integration
- manual restart validation for timeline and persistence durability plus launch-readiness QA
- manual first-run, recovery, and responsiveness QA evidence
- remaining AI transparency polish and release verification
- launch hardening against the V1 behavior contract

## Active Workstreams

- `Templates Completion`: finish the already-built template foundation so it feels shipped and trustworthy
- `URL Job Import`: harden the supported provider flows, blocked-fetch behavior, and manual recovery UX
- `Attachments`: validate durability and workflow fit for the existing application-scoped file surface
- `Workflow Trust Polish`: improve first-run guidance, empty states, validation, failure handling, and UX consistency
- `Data Model Hardening`: protect local-first reliability through careful persistence and migration work

## Immediate Next Build

Close the remaining launch blockers with manual QA-backed hardening and release review.

The next concrete target is to run manual QA against first-run, import, attachments, persistence, settings, and timeline behavior, record evidence directly against the V1 matrix, close any provider-hardening gaps that surface, and then run the V1 release checklist against the actual app.

## Documentation

- [Project Plan](./docs/PROJECT_PLAN.md) for current execution priorities, active workstreams, sequencing, risks, and immediate next builds
- [Roadmap](./docs/ROADMAP.md) for long-term product direction, release evolution, and strategic sequencing
- [V1 Behavior Spec](./docs/versions/V1/BDD.md) for the behavior-driven contract covering all V1 workflow behavior
- [Requirement ID System](./docs/REQUIREMENT_ID_SYSTEM.md) for stable cross-document requirement references
- [V1 Implementation Plan](./docs/versions/V1/IMPLEMENTATION_PLAN.md) for status-aware implementation slices and remaining launch work
- [V1 QA Matrix](./docs/versions/V1/QA_MATRIX.md) for behavior-to-validation coverage tracking
- [V1 Manual QA Commands](./docs/versions/V1/MANUAL_QA_COMMANDS.md) for the repeatable macOS smoke-test command path and script entrypoint
- [V1 Release Checklist](./docs/versions/V1/RELEASE_CHECKLIST.md) for final launch gating against the quality bar
- [V1 Completion Plan](./docs/versions/V1/COMPLETION_PLAN.md) for the operating loop that uses this system to get V1 shipped
- [Job Import Plan](./docs/JOB_IMPORT_PLAN.md) for URL import scope and parser architecture
- [Cover Letter AI Plan](./docs/COVER_LETTER_AI_PLAN.md) for grounded drafting workflow and AI contract details
- [Local Model Strategy](./docs/LOCAL_MODEL_STRATEGY.md) for local inference direction and runtime assumptions
