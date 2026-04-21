# V4 - Opportunity Intelligence + UX Simplification

Status:
Pre-execution — required docs populated, ready for planning review before implementation begins.

## Goal

Help users choose where to spend effort instead of treating every job as equal, while simplifying and optimizing the UI so the product feels faster and cleaner to use every week.

## User Value

Users can prioritize better opportunities, avoid low-fit applications, and focus their time where conversion odds are stronger — all within a UI that gets out of the way and respects their time.

## Keystone Features

- Fit scoring and opportunity prioritization across jobs and personas
- Simplified, streamlined UI that reduces friction and cognitive load

## Scope

### Opportunity Intelligence

- job fit scoring against persona, evidence, and requirements
- opportunity prioritization queue that surfaces what to act on next
- gap detection between current evidence and target role requirements
- recommendation surfaces that influence action, not just passive browsing

### UX Simplification

- navigation restructuring to reduce steps and surface key actions faster
- workflow streamlining for common repeated tasks
- improved information hierarchy and visual clarity across views
- contextual empty states that guide the user toward the next useful action

## Relationship To Roadmap

Ref: `RM` V4 - Opportunity Intelligence

V4 extends V3 (Persona Engine) by adding intelligence about which opportunities are worth pursuing and restructures the UI surface to support faster, more confident daily use. The UX improvements are not cosmetic — they are shaped by the new intelligence surfaces and the behavioral patterns that V1-V3 established.

## Required Docs

- [BDD.md](./BDD.md) — V4 behavior contract
- [IMPLEMENTATION_PLAN.md](./IMPLEMENTATION_PLAN.md) — implementation slices
- [QA_MATRIX.md](./QA_MATRIX.md) — validation strategy
- [RELEASE_CHECKLIST.md](./RELEASE_CHECKLIST.md) — ship gate
- [COMPLETION_PLAN.md](./COMPLETION_PLAN.md) — operating loop

## Non-Goals

- automated mass applying
- prediction theater without grounded data
- recruiter marketplace features
- full redesign that breaks V1-V3 learned patterns
- personalization that relies on cloud data or external signals
