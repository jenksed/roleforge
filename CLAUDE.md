# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
swift build               # Debug build
swift build -c release    # Release build
swift test                # Run all tests
swift test --filter <TestName>  # Run a single test
```

## Architecture

RoleForge is a local-first macOS app (SwiftUI, macOS 14+, Swift 6.0, SPM). Two targets: `RoleForgeApp` (entry point) and `RoleForgeCore` (all business logic, testable library).

### State & Persistence

`AppStore` is the single `@Observable` state container. Changes trigger `AppPersistence.saveSnapshot()`, which writes an atomic JSON snapshot to `~/Library/Application Support/RoleForge/`. `AppSnapshot` holds the full graph: personas, applications, templates, and settings.

### AI Layer

`AIClient` is a protocol with four operations: `summarize`, `extractKeywords`, `suggestPersonaFit`, `draftCoverLetter`. `AIWorkspace` is the facade that views call. The only real backend is `OllamaAIClient` (local inference at `http://127.0.0.1:11434`); `NullAIClient` is the disabled no-op. All AI outputs are **grounded** — cover letter citations map back to specific resume bullet UUIDs.

### Job Import

`HTMLJobImporter` detects the ATS provider and dispatches to a parser: `GreenhouseJobParser` (DOM), `IndeedJobParser` (content extraction), `LinkedInJobParser` (JSON-LD). Falls back to manual entry for unsupported sites.

### Key Models

- `Persona` — career "lane" with resume versions and bullet library
- `ApplicationRecord` — job application with status, attachments, cover letter versions
- `WorkflowTemplate` — reusable cover letter / resume-tailoring / application-pack templates

### Testing

Uses Apple's `Testing` framework (`#expect`, not XCTest assertions). Tests are in `Tests/RoleForgeCoreTests/`. `V1SmokeTests.swift` validates parsers against all three job sites. Use stub clients (`StubAIClient`) for isolation.

## Startup Order

When starting work in this repo, read in this order:

1. `README.md`
2. `docs/PROJECT_PLAN.md` — source of truth for current priorities, active workstreams, sequencing, and risks
3. `docs/versions/V1/BDD.md` — behavior contract for V1 work
4. `docs/REQUIREMENT_ID_SYSTEM.md` — before adding or changing requirement references
5. `docs/versions/V1/IMPLEMENTATION_PLAN.md` — status-aware implementation slices
6. `docs/versions/V1/QA_MATRIX.md` — when validating or closing work
7. `docs/versions/V1/RELEASE_CHECKLIST.md` — when assessing launch readiness
8. `docs/versions/V1/COMPLETION_PLAN.md` — execution loop for getting V1 shipped
9. `docs/VERSION_DOCUMENT_SYSTEM.md` — before starting any new version beyond V1
10. `docs/ROADMAP.md` — long-term direction only
11. Supporting docs in `docs/` when the active task touches those areas

## Working Defaults

| Question | Start here |
|---|---|
| What should we build next? | `docs/PROJECT_PLAN.md` |
| What behavior must this satisfy? | `docs/versions/V1/BDD.md` |
| What remains to implement? | `docs/versions/V1/IMPLEMENTATION_PLAN.md` |
| How do we validate this? | `docs/versions/V1/QA_MATRIX.md` |
| Are we ready to ship? | `docs/versions/V1/RELEASE_CHECKLIST.md` |
| How do we reach V1? | `docs/versions/V1/COMPLETION_PLAN.md` |
| Starting a new version? | `docs/VERSION_DOCUMENT_SYSTEM.md` |
| Long-term strategy? | `docs/ROADMAP.md` |

## Documentation Rules

- `README.md` is the root entrypoint — keep it current as milestones and workstreams change. Do not expand it into a full planning document.
- Execution planning lives in `docs/PROJECT_PLAN.md`; implementation sequencing in `docs/versions/V1/IMPLEMENTATION_PLAN.md`; validation in `docs/versions/V1/QA_MATRIX.md`.
- Use requirement IDs (e.g. `Implements: V1B-F09-S01`) when referencing behavior in docs, tasks, tests, or implementation slices. Preserve existing stable IDs once committed.
- When a feature is partially built, update docs to distinguish completed foundation from remaining work — do not treat it as greenfield.
- Do not begin V2 execution until V2 has a full operating system in place (behavior spec, stable numbering, implementation plan, QA matrix, release checklist, completion plan). If a `docs/versions/V2/` directory exists but files are empty, populate the docs before writing product code.
