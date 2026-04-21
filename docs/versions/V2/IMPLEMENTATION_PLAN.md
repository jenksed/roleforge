# V2 Implementation Plan - Trusted Tailoring

> See [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V2/BDD.md) for the behavior contract, [PROJECT_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/PROJECT_PLAN.md) for execution priorities, and [REQUIREMENT_ID_SYSTEM.md](/Users/joshuajenks/Projects/RoleForge/docs/REQUIREMENT_ID_SYSTEM.md) for ID usage.

## V2I-01 Purpose

This document translates the V2 "Trusted Tailoring" behavior contract into implementation slices.

V2 focus: Evidence grounding, citation support, and provenance visibility.

## V2I-02 Foundation Slices

### V2I-02-A Structured Evidence Prompting

Status:
Planned

Refs:
`V2B-F01-S01`, `V2B-F01-S02`

Implementation:
- update `AIWorkspace` to assign stable IDs to persona bullets and resume segments before sending to AI
- modify prompt templates in `AIWorkspace` to require numbered citations in JSON or Markdown outputs
- enhance `OllamaAIClient` to handle system instructions for structured source-linkage

### V2I-02-B Citation Model & Data Hardening

Status:
Planned

Refs:
`V2B-F02-S01`, `V2B-F02-S03`

Implementation:
- extend `ApplicationRecord.CoverLetterVersion` to store `citations` and `rationale`
- create a `SourceLink` model that maps a citation ID (e.g., "[1]") to a persona bullet ID or resume segment
- ensure citations persist across app reloads and version saves

### V2I-02-C Hallucination Detection Engine

Status:
Planned

Refs:
`V2B-F03-S01`, `V2B-F03-S02`

Implementation:
- develop a local post-processing step that cross-references AI claims against the numbered input evidence
- flag claims that have no matching citation or where the citation ID is invalid
- update `ApplicationDetailView` to show "Unsupported Claim" warnings in the UI

### V2I-02-D Provenance & Rationale UI

Status:
Planned

Refs:
`V2B-F02-S02`, `V2B-F04-S01`, `V2B-F16-S03` (V1 ref)

Implementation:
- build a "Source Reasoning" overlay for cover letter drafts
- implement interactive highlights: clicking a citation scrolls to/highlights the source in the persona sidebar
- surface "Why This Choice" rationale text in the draft review workflow

## V2I-03 Build Sequence

1. `V2I-03-01` **Prompt & Model Updates**: Enable structured citations in AI responses.
2. `V2I-03-02` **Data Model Expansion**: Support storage of citations and rationale in application records.
3. `V2I-03-03` **Basic Provenance UI**: Show raw citations and basic source links.
4. `V2I-03-04` **Hallucination Checking**: Implement the validation pass for unsupported claims.
5. `V2I-03-05` **Interactive Highlights**: Connect citations directly to the source UI for high-trust review.

## V2I-04 Test Priorities

### V2I-04-A Automated Verification
- unit tests for citation parsing from AI strings
- validation tests that flag invented claims (hallucination smoke tests)
- persistence tests for versioned drafts with metadata

### V2I-04-B Manual QA Focus
- qualitative review: are the AI's "rationales" actually helpful?
- UI responsiveness during citation highlighting
- accuracy of source links across multiple personas

## V2I-05 Success Criteria
- a user can click a sentence in a generated draft and see exactly which resume bullet it came from
- the system proactively warns the user if the AI makes up a skill or experience
- drafting time decreases because review is faster with grounded evidence
