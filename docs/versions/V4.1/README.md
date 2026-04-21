# V4.1 - Usability Polish + Codebase Refactor

Status:
Pre-execution — required docs populated, ready for planning review before implementation begins.

## Goal

Take everything built in V1–V4 and make it easier to use and easier to maintain.

V4.1 is a focused polish and refactor release. No new features. No new data models. The goal is a product that feels faster and more intentional to use, backed by a codebase where large files have been decomposed and business logic lives outside views.

## User Value

Users encounter fewer rough edges in daily workflows. Actions are more discoverable, feedback is more immediate, and the product feels like a finished tool rather than a feature collection.

## Keystone Changes

- Decompose `ApplicationDetailView` (1074 lines) into focused sub-views and a dedicated view model
- Extract business logic from `AppStore` (704 lines) into purpose-specific services
- Rationalize `RootView` (410 lines) by pulling navigation logic into a coordinator
- Improve empty states, loading states, and error feedback across all primary views
- Reduce interaction steps for the most common daily actions (status changes, note entry, cover letter access)
- Polish visual consistency: spacing, typography, and state transitions across views

## Scope

### UX Polish

- reduce steps to common actions without breaking navigation structure
- improve discoverability of secondary actions (keyboard shortcuts, context menus, toolbar placement)
- improve empty-state and error-state visual quality
- more consistent feedback for async AI operations (progress, success, failure)
- clearer status transitions on `ApplicationRecord`

### Codebase Refactoring

- decompose `ApplicationDetailView` into sub-views: cover letter panel, resume review panel, AI action panel, attachment panel, notes/timeline panel
- extract `ApplicationDetailViewModel` to hold coordination logic currently in the view
- split `AppStore` concerns: extract a `TemplateStore`, a `PersonaStore`, and an `ApplicationStore` while keeping `AppStore` as the public facade
- rationalize `RootView` navigation: move sidebar/column selection state into a `NavigationCoordinator`
- extract `HallucinationDetector` private type from `ApplicationDetailView` into its own file
- enforce consistent naming across view files, model files, and service files

## Relationship To Roadmap

Ref: `RM` V4 - Opportunity Intelligence (polish phase)

V4.1 is the finishing layer of the V4 generation. V4 shipped the intelligence and UX restructuring capability. V4.1 makes the result feel complete and makes the codebase ready to support V5 (Contact Intelligence) without accruing further debt.

## Required Docs

- [BDD.md](./BDD.md) — V4.1 behavior contract
- [IMPLEMENTATION_PLAN.md](./IMPLEMENTATION_PLAN.md) — implementation slices
- [QA_MATRIX.md](./QA_MATRIX.md) — validation strategy
- [RELEASE_CHECKLIST.md](./RELEASE_CHECKLIST.md) — ship gate
- [COMPLETION_PLAN.md](./COMPLETION_PLAN.md) — operating loop

## Non-Goals

- new intelligence features (V4 scope)
- new data models or new persistence schemas
- cloud sync or network features
- redesigning navigation from scratch
- introducing new AI capabilities or backends
- V5 contact intelligence work
