# RoleForge V2 Completion Plan - Trusted Tailoring

> See [PROJECT_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/PROJECT_PLAN.md) for current priorities, [IMPLEMENTATION_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V2/IMPLEMENTATION_PLAN.md) for slices, and [QA_MATRIX.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V2/QA_MATRIX.md) for validation.

## Purpose

This document explains the execution loop for V2 "Trusted Tailoring."

V2 goal: 
Move from generic generation to evidence-grounded tailoring that users can trust.

## CP-01 Core Execution Loop

For every V2 work item:
1. Choose behavior IDs from `docs/versions/V2/BDD.md`.
2. Implement against the slice in `docs/versions/V2/IMPLEMENTATION_PLAN.md`.
3. Update status in `docs/versions/V2/QA_MATRIX.md`.
4. Close only when it satisfies the `RELEASE_CHECKLIST.md`.

## CP-02 Completion Phases

### CP-02-A Phase 1: Grounding Foundations
- **Goal**: Enable structured, cited AI outputs.
- **Key Refs**: `V2B-F01`, `V2B-F02-S01`
- **Definition of Done**: AI Workspace builds requests with numbered evidence modules; model returns citations.

### CP-02-B Phase 2: Provenance Storage & Persistence
- **Goal**: Ensure citations and rationale survive restarts.
- **Key Refs**: `V2B-F02-S03`, `V1B-F02` (Foundation)
- **Definition of Done**: `CoverLetterVersion` stores source links; snapshot persistence is verified.

### CP-02-C Phase 3: Truthful Verification UI
- **Goal**: Build the UI for inspecting sources and rationale.
- **Key Refs**: `V2B-F02-S02`, `V2B-F04`
- **Definition of Done**: Clicking citations highlights source text; rationale is visible in review.

### CP-02-D Phase 4: Hallucination Detection & Hardening
- **Goal**: Proactively flag ungrounded claims.
- **Key Refs**: `V2B-F03`
- **Definition of Done**: Post-processing pass identifies unverified text; UI shows warning markers.

### CP-02-E Phase 5: Launch Hardening
- **Goal**: Final QA and checklist completion.
- **Key Refs**: `V1B-F31` (V1 gate ref), `RC-05`
- **Definition of Done**: Final smoke pass for V2 is recorded; release checklist is PASS.

## CP-03 Done Rules
A V2 work item is done when:
- It satisfies the grounding contract in `BDD.md`.
- Citations are accurate and persistent.
- Hallucination detection flags obviously fake content in smoke tests.
- UI interaction for source inspection is verified in the live macOS app.

## CP-04 Recommended Next Sequence
1. **AI Request Updates**: Numbered evidence prompting in `AIWorkspace`.
2. **Citation Extraction**: Parse citations from AI output strings.
3. **Data Model Updates**: Extend `ApplicationRecord` to store V2 metadata.
4. **Interactive Highlights**: Connect citations to source UI.
5. **Hallucination Detection**: Implement the cross-reference validation pass.
