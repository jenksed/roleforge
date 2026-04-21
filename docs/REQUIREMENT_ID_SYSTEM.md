# RoleForge Requirement ID System

## Purpose

This document defines the numbering system used across planning, behavior, implementation, QA, and documentation in RoleForge.

The goal is to make requirements easy to reference from document to document without depending on unstable heading text.

## Core Rules

- Every stable requirement should have an ID.
- IDs must be treated as durable references.
- Prefer referencing IDs over copying long requirement text into another document.
- Do not renumber existing IDs after they appear in committed documentation, tickets, tests, or code comments.
- If a requirement moves or changes priority, keep the same ID unless the requirement meaning changes substantially.
- If a requirement is removed, mark the ID as deprecated instead of reusing it.

## Document Prefixes

Use a short prefix per document family.

- `V1B` for `docs/versions/V1/BDD.md`
- `V1I` for `docs/versions/V1/IMPLEMENTATION_PLAN.md`
- `V4B` for `docs/versions/V4/BDD.md`
- `V4I` for `docs/versions/V4/IMPLEMENTATION_PLAN.md`
- `V41B` for `docs/versions/V4.1/BDD.md`
- `V41I` for `docs/versions/V4.1/IMPLEMENTATION_PLAN.md`
- `PLAN` for `docs/PROJECT_PLAN.md` when stable execution items need IDs
- `RM` for `docs/ROADMAP.md`
- `AGS` for `AGENTS.md` only if stable operating rules need cross-references

## ID Shapes

Use the following patterns.

Behavior rules:

- `V1B-R01`
- `V1B-R02`

Scope items:

- `V1B-SCP01`
- `V1B-OOS01`

Quality bar items:

- `V1B-QB01`

Feature groups:

- `V1B-F01`
- `V1B-F02`

Scenarios:

- `V1B-F01-S01`
- `V1B-F01-S02`

## How To Number New BDD Items

1. Add the next available feature number in `docs/versions/V1/BDD.md`.
2. Add scenarios under that feature using the next available scenario number.
3. Keep the feature ID stable even if the priority changes from `P1` to `P0`, or vice versa.
4. Do not renumber later features just to close gaps.

Example:

- Existing last feature: `V1B-F31`
- Next new feature: `V1B-F32`
- First scenario under it: `V1B-F32-S01`

## How To Change Existing Items

If wording changes but the meaning stays substantially the same:

- keep the same ID

If the requirement splits into multiple distinct requirements:

- keep the original ID on the closest surviving requirement
- add new IDs for the newly separated requirements

If a requirement is removed:

- mark it as deprecated in place or in change notes
- do not reuse the old ID

## How Other Docs Should Reference IDs

Other documents should reference requirement IDs directly when they depend on BDD behavior.

Examples:

- `Refs: V1B-F09-S01, V1B-F10-S02`
- `Implements: V1B-F15-S01`
- `Blocked by: V1B-F18-S03`
- `Tests: V1B-F21-S02`

Use these references in:

- project planning
- implementation plans
- QA test cases
- issue descriptions
- PR notes
- code comments when the traceability is useful

## When To Create IDs Outside The BDD

Create IDs in other documents only when the content needs to be referenced repeatedly across documents.

Use IDs for:

- stable milestones
- implementation slices
- release-critical risks
- long-lived operating rules

Do not create IDs for:

- throwaway notes
- temporary brainstorming
- one-off commentary

## Maintenance Workflow

When updating RoleForge docs:

1. Check whether the behavior already has an ID.
2. Reuse that ID if the meaning matches.
3. Add a new ID only when the requirement is genuinely new.
4. Update cross-references in related docs if the change affects execution or QA.
5. Preserve completed work references instead of rewriting history.

## Agent Expectation

Agents working in this repository should:

- read and use this numbering system
- cite requirement IDs when updating plans or implementation docs
- preserve stable IDs during rewrites
- avoid inventing alternate ad hoc numbering schemes
