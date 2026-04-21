# RoleForge Version Document System

## Purpose

This document defines the required document structure for each product version.

The goal is to prevent new version work from starting without the same operating discipline used for V1.

## Required Version Documents

Each version should have a directory at:

- `docs/versions/V1/`
- `docs/versions/V2/`
- `docs/versions/V3/`
- `docs/versions/V4/`
- `docs/versions/V5/`
- `docs/versions/V6/`
- `docs/versions/V7/`
- `docs/versions/V8/`
- `docs/versions/V9/`
- `docs/versions/V10/`

Each version directory should contain these required files:

- `README.md`
- `BDD.md`
- `IMPLEMENTATION_PLAN.md`
- `QA_MATRIX.md`
- `RELEASE_CHECKLIST.md`
- `COMPLETION_PLAN.md`

## Meaning Of Each File

`README.md`

- short version summary
- scope and goals
- relationship to roadmap and current project plan

`BDD.md`

- behavior contract for that version
- must use stable requirement IDs

`IMPLEMENTATION_PLAN.md`

- implementation slices
- status-aware sequencing
- direct references to behavior IDs

`QA_MATRIX.md`

- behavior-to-validation mapping
- status of test and QA coverage

`RELEASE_CHECKLIST.md`

- version ship gate
- required quality and launch checks

`COMPLETION_PLAN.md`

- operating loop for using the document set to finish that version

## Execution Rule

A version is not ready for implementation just because its directory exists.

Empty or placeholder required files mean:

- the version is scaffolded
- the version is not ready for execution
- implementation should not begin until the required files are populated enough to guide real work

## Minimum Readiness Standard Before Starting A New Version

Before implementation starts on a new version:

1. `README.md` defines the version goal and scope.
2. `BDD.md` exists with meaningful behavior coverage and stable IDs.
3. `IMPLEMENTATION_PLAN.md` defines execution slices and status.
4. `QA_MATRIX.md` defines validation strategy.
5. `RELEASE_CHECKLIST.md` defines the ship gate.
6. `COMPLETION_PLAN.md` defines how the team will use the system to finish the version.

If those files are still empty or placeholder-only:

- the version remains pre-execution
- the next task is to fill the docs, not to build product code

## Relationship To Existing V1 Docs

V1 now uses `docs/versions/V1/` as the canonical home for its required operating docs.

Those canonical files are:

- `docs/versions/V1/BDD.md`
- `docs/versions/V1/IMPLEMENTATION_PLAN.md`
- `docs/versions/V1/QA_MATRIX.md`
- `docs/versions/V1/RELEASE_CHECKLIST.md`
- `docs/versions/V1/COMPLETION_PLAN.md`

The root-level shared docs still remain valid for:

- `docs/PROJECT_PLAN.md`
- `docs/ROADMAP.md`
- `docs/REQUIREMENT_ID_SYSTEM.md`
- supporting implementation and strategy documents

## Agent Expectation

Agents should:

- check the version directory before starting version-specific planning or implementation
- treat placeholder files as scaffolding, not authorization
- fill missing required docs before starting new-version execution work
- preserve stable IDs and cross-document references when a version becomes active
