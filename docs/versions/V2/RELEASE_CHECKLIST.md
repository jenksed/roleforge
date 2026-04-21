# RoleForge V2 Release Checklist - Trusted Tailoring

> See [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V2/BDD.md) for the launch contract, [QA_MATRIX.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V2/QA_MATRIX.md) for validation coverage, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for ID usage.

## Purpose

This checklist is the final release gate for V2.

Use it when deciding whether RoleForge is ready to ship `V2 - Trusted Tailoring`.

## RC-01 Quality Bar Gate (V2 Specific)

- `RC-01-01` `V2B-QB01` AI claims are visibly tied to user-provided evidence.
- `RC-01-02` `V2B-QB02` Hallucination check is active and blocking unverified exports.
- `RC-01-03` `V2B-QB03` Source reasoning is understandable for a professional user.
- `RC-01-04` `V2B-QB04` Data privacy is maintained during grounded prompting.

## RC-02 P0 Behavior Gate

- `RC-02-01` `V2B-F01` Evidence selection and prompt grounding are verified.
- `RC-02-02` `V2B-F02` Source linkage and provenance UI are live and durable.
- `RC-02-03` `V2B-F03` Hallucination detection engine flags inventions.
- `RC-02-04` `V2B-F04` Tailoring rationale is visible and helpful.
- `RC-02-05` `V2B-F25` (V1 Ref) Source-linked rationale is verified.

## RC-03 QA Gate

- `RC-03-01` `docs/versions/V2/QA_MATRIX.md` has no `P0` items left without a validation path.
- `RC-03-02` Highest-value automated grounding checks are passing.
- `RC-03-03` Manual provenance UI pass shows high responsiveness and accuracy.
- `RC-03-04` AI prompt snapshot tests are verified against intended grounding constraints.

## RC-04 Scope Discipline Gate

- `RC-04-01` V2 focuses strictly on trust through grounding, not speculative automation.
- `RC-04-02` No black-box generation flows remain for P0 surfaces.

## RC-05 Final Release Decision

V2 is ready to ship only when:
- the quality bar for "Truthful AI" is met
- the grounding contract in `BDD.md` is fully satisfied
- the provenance UI provides a real trust advantage over generic generation
