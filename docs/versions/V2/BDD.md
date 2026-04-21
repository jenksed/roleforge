# RoleForge V2 Behavior Spec - Trusted Tailoring

> See [ROADMAP.md](/Users/joshuajenks/Projects/RoleForge/docs/ROADMAP.md) for long-term direction and [docs/versions/V1/BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V1/BDD.md) for the foundational contract.

## 1. Purpose

This document defines the V2 behavior contract for "Trusted Tailoring."

V2 goal: 
Make RoleForge's AI outputs inspectable, truthful, and visibly grounded in user evidence so users can trust the system as a professional assistant.

## 2. V2 Product Rules

- `V2B-R01` AI outputs must cite their sources within the persona or resume evidence.
- `V2B-R02` Claims that cannot be mapped to user evidence must be flagged as "Unsupported."
- `V2B-R03` The reasoning for a specific tailoring choice must be visible to the user.
- `V2B-R04` User privacy remains paramount; grounding data never leaves the local environment except where the active local model is processed.
- `V2B-R05` Grounding is a quality gate for drafting, not just an overlay.

## 3. V2 Scope

In scope:
- `V2B-SCP01` source-linked rationale for cover letter drafts
- `V2B-SCP02` evidence-grounded resume-to-job gap analysis
- `V2B-SCP03` automated "Hallucination Check" for generated content
- `V2B-SCP04` provenance UI (Source Reasoning) in drafting and review surfaces
- `V2B-SCP05` prompt engineering for structured, cited AI outputs

Out of scope:
- `V2B-OOS01` multi-document synthesis beyond current persona/resume/job
- `V2B-OOS02` autonomous fact-checking against external web sources
- `V2B-OOS03` real-time editing of source evidence from the review surface

## 4. P0 - Must Ship For V2

## [V2B-F01] Evidence Selection & Grounding

Priority: `P0`

### [V2B-F01-S01] AI requests include structured evidence modules

Given a drafting or review task is initiated  
When RoleForge builds the AI request  
Then it should include explicit, numbered evidence modules from the persona bullets and resume context  
So the model can refer to them by ID

### [V2B-F01-S02] AI prioritization of evidence is visible

Given multiple pieces of evidence exist  
When the model selects specific bullets or facts for a draft  
Then the rationale for that selection should be captured  
And presented to the user during review

## [V2B-F02] Source Linkage & Provenance

Priority: `P0`

### [V2B-F02-S01] Generated drafts include source citations

Given a cover letter or tailoring recommendation is generated  
When the output is presented  
Then specific claims or paragraphs should include visible citations (e.g., [Bullet #4])  
Linking back to the original source text

### [V2B-F02-S02] User can inspect the source of any claim

Given a cited claim exists in a draft  
When the user interacts with the citation  
Then RoleForge should highlight the original persona or resume text that provided the evidence

### [V2B-F02-S03] Provenance remains durable across versions

Given a user saves a version of a grounded draft  
When they reopen that version  
Then the source links and rationale should remain intact and inspectable

## [V2B-F03] Hallucination Detection

Priority: `P0`

### [V2B-F03-S01] System flags unsupported claims

Given an AI-generated draft contains a claim not found in the input evidence  
When the draft is processed for review  
Then RoleForge should flag the claim as "Unsupported" or "Requires Manual Verification"  
And warn the user before they export the document

### [V2B-F03-S02] Explicit warnings for missing evidence

Given the AI identifies a job requirement that the user lacks evidence for  
When gap analysis is performed  
Then it should be labeled as a "Known Gap" based on missing data, not a generic coaching tip

## [V2B-F04] Tailoring Rationale

Priority: `P0`

### [V2B-F04-S01] "Why This Choice" is visible for key edits

Given the AI suggests a specific tailoring change  
When the user reviews the draft  
Then they should be able to see a concise rationale (e.g., "Highlighted leadership because the role requires team management")

## 5. P1 - Strongly Recommended

## [V2B-F05] Interactive Grounding Adjustments

Priority: `P1`

### [V2B-F05-S01] User can swap evidence sources

Given a draft uses a specific persona bullet  
When the user prefers a different piece of evidence  
Then they should be able to request a redraft using the preferred source link

## 6. V2 Definition Of Done

- `V2B-DOD01` All P0 behaviors are implemented and verified.
- `V2B-DOD02` AI outputs include structured citations for at least 80% of factual claims.
- `V2B-DOD03` Hallucination detection flags obvious inventions in smoke tests.
- `V2B-DOD04` Source reasoning UI is accessible in both cover letter and resume review surfaces.
