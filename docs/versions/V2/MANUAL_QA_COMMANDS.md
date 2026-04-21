# V2 Manual QA Commands - Trusted Tailoring

> See [QA_MATRIX.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V2/QA_MATRIX.md) for validation coverage and [BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V2/BDD.md) for the behavior contract.

## Purpose

This document provides scripted smoke tests for V2 "Trusted Tailoring" features.

## V2-QA-01 Trusted Tailoring Flow

### Scenario: Verify Grounding and Provenance
1. **Reset State**: Launch RoleForge with an isolated support directory.
   ```bash
   ./scripts/qa/live-ui-smoke.sh --isolated
   ```
2. **Setup Persona**:
   - Create a persona "Senior Engineer".
   - Add two specific bullets with metrics (e.g., "Reduced latency by 40% using Redis").
3. **Setup Application**:
   - Create a manual application for "Company X".
   - Paste a job description that mentions "High-performance systems" and "Redis".
4. **Generate Grounded Draft**:
   - Trigger a cover letter draft.
   - **Expectation**: The draft should include numbered citations like `[1]` or `[Bullet #1]`.
5. **Verify Provenance UI**:
   - Click a citation in the review surface.
   - **Expectation**: The corresponding "Senior Engineer" bullet should be highlighted in the sidebar or a provenance overlay.
6. **Verify Rationale**:
   - Click "Why This Choice" or a similar info icon.
   - **Expectation**: The system should explain: "Linked Redis experience because the JD requires high-performance systems knowledge."

## V2-QA-02 Hallucination Check

### Scenario: Verify Detection of Invented Claims
1. **Trigger Hallucination**:
   - Manually edit a draft to include a skill not in the persona (e.g., "5 years of Rust experience" when the persona only has Java).
2. **Review Validation**:
   - Save or refresh the review state.
   - **Expectation**: RoleForge should flag the "Rust" claim as "Unsupported" or "Requires Manual Verification."

## V2-QA-03 Persistence & Relaunch

### Scenario: Verify Citations Survive Restart
1. **Save Draft**: Save a grounded version of a cover letter.
2. **Restart App**:
   ```bash
   # Quit and restart
   ./scripts/qa/live-ui-smoke.sh --keep-running
   ```
3. **Verify State**:
   - Reopen the same application and draft version.
   - **Expectation**: All citations and source highlights should still work correctly.
