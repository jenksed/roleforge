# RoleForge V2 QA Matrix - Trusted Tailoring

> See [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V2/BDD.md) for the source behavior contract, [IMPLEMENTATION_PLAN.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V2/IMPLEMENTATION_PLAN.md) for technical slices, and [RELEASE_CHECKLIST.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V2/RELEASE_CHECKLIST.md) for final release gates.

## QA-01 V1 Behavior Validation Mapping

| Behavior ID | Behavior | Priority | Validation Type | Current Status | Evidence Needed |
| --- | --- | --- | --- | --- | --- |
| `V2B-F01` | Evidence Selection & Grounding | P0 | Hybrid | Implemented | `AIWorkspace.draftCoverLetter` sends numbered bullets; `OllamaAIClient` instructs citations in prompt; citations parsed and stored. Needs prompt snapshot unit tests. |
| `V2B-F02` | Source Linkage & Provenance | P0 | Hybrid | Implemented | `CoverLetterReviewSheet` shows Source Evidence panel; citations persist in `CoverLetterVersion`. Needs live UI verification (click-to-highlight not yet interactive). |
| `V2B-F03` | Hallucination Detection | P0 | Hybrid | Implemented | `HallucinationDetector.scan` in `ApplicationDetailView.swift`; export gate shows confirmation dialog when unsupported claims exist. Needs unit tests. |
| `V2B-F04` | Tailoring Rationale | P0 | Manual | Implemented | "Why This Choice" GroupBox shown in `CoverLetterReviewSheet`. Needs qualitative review pass. |
| `V2B-F05` | Interactive Grounding | P1 | Manual | Not Started | Evidence swap redraft workflow not yet built. |

## QA-02 Detailed Coverage Priorities

### QA-02-A Highest-value automated coverage
- `QA-02-A01` citation ID extraction from AI strings
- `QA-02-A02` valid citation mapping to persona/resume IDs
- `QA-02-A03` hallucination detection flags obviously invented IDs or text
- `QA-02-A04` persistence round-trip for citations and rationale in application records

### QA-02-B Highest-value manual QA passes
- `QA-02-B01` provenance UI responsiveness (click citation -> highlight source)
- `QA-02-B02` "Why This Choice" clarity and helpfulness across multiple personas
- `QA-02-B03` failure-mode behavior: clear warnings when citations are broken or missing

## QA-03 Exit Rule
V2 is QA-complete only when:
- P0 features satisfy the grounding contract in `BDD.md`
- Hallucination detection prevents obviously invented experience from reaching export
- Source provenance UI is verified in live macOS app passes

## QA-04 Manual QA Session Log

### QA-04-2026-04-20-A
Date: `2026-04-20`
Tester: RoleForge Agent
Scope: Pre-development audit
Result: Scaffold complete; implementation required before live validation.

### QA-04-2026-04-20-B
Date: `2026-04-20`
Tester: RoleForge Agent
Scope: P0 feature implementation — V2B-F01 through V2B-F04
Result: All P0 behaviors implemented. `HallucinationDetector` added. Source Evidence panel and "Why This Choice" section added to `CoverLetterReviewSheet`. Export gate added for unsupported claims. Citation persistence bug fixed in `saveCurrentVersion` and `loadCoverLetterVersion`. "Known Gap" label added to `ResumeReviewView`. Build: clean. Manual QA and unit tests remain.
