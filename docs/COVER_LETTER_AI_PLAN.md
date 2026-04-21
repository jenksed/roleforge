# Cover Letter AI Plan

## Goal
Generate custom cover letters from:
- a selected persona
- uploaded resume files
- the application's job description
- a local AI backend, with a small 4-bit instruct model as the production baseline

## Product Intent
RoleForge should not treat cover letters as generic chat output. The cover letter flow should be a structured task with explicit inputs and reviewable output.

The user flow is:
1. Upload resume files for a persona in `PDF`, `.doc`, and/or `TXT`.
2. Create or select an application.
3. Paste the job description.
4. Select the persona linked to that application.
5. Ask the AI system to draft a cover letter.
6. Review and edit the draft before storing or exporting it.

## Required Inputs

### Persona context
- persona name
- headline
- summary
- keywords
- achievement bullets

### Application context
- company
- role title
- job description
- extracted job-description keywords

### Resume context
- uploaded resume file metadata
- extracted text when available

## Resume Ingestion Strategy

### Current implementation
- Resume files are uploaded and stored per persona.
- The app supports one stored file each for `PDF`, `.doc`, and `TXT`.
- TXT resumes can be read directly and passed to the AI layer as plain text.
- PDF resumes are parsed with native PDF text extraction.
- `.doc` resumes are parsed with native attributed-string document reading.

### Required next step
The current extraction layer is best-effort. Quality still depends on the source file:
- TXT is the cleanest input
- `.doc` depends on successful document decoding
- PDF depends on the PDF containing extractable text rather than scanned imagery

The next hardening step is fallback conversion or OCR for documents that do not yield usable text.

## AI Request Contract
The app should construct a typed request with:
- company
- role title
- full job description
- persona summary and keywords
- selected achievement bullets
- extracted job-description keywords
- resume file metadata
- extracted resume text when available

This contract should stay stable across backends so the app logic does not care whether the active backend is:
- disabled
- Ollama-backed local
- llama.cpp-backed local
- experimental 1-bit local

## Production Backend Requirements

### Functional requirements
- Accept a structured cover-letter request
- Produce a draft body
- Optionally return rationale or trace metadata
- Fail gracefully without overwriting existing user content

### Runtime requirements
- Local model load and availability status
- Explicit backend selection
- Bounded prompt size
- Clear error states when memory or model assets are unavailable

### Prompt requirements
The cover-letter prompt should:
- prioritize persona truth over generic phrasing
- use job-description keywords intentionally, not mechanically
- ground claims in resume text or stored bullets
- avoid invented experience
- return plain text in a predictable structure

## Model Priority

### Production default
- small 3B instruct model in 4-bit quantization
- target baseline: Qwen2.5 3B Instruct GGUF via Ollama or llama.cpp

### Fallback
- 1.7B instruct model for low-memory or fast-summary mode

### Experimental path
- native 1-bit models remain an optimization track, not the default user experience

## What Is Implemented Now
- Typed `CoverLetterDraftRequest` and `CoverLetterDraft` models
- `AIClient` support for cover-letter drafting
- `AIWorkspace` path that combines persona data, job description, and resume contexts
- Ollama client prototype for local generation
- TXT, `.doc`, and PDF resume text extraction from stored persona assets
- Application-level `Draft Cover Letter` action
- Draft body and rationale saved onto the application record
- Placeholder generation through the disabled backend

## What Still Needs To Be Built
- Real cover-letter file storage and export
- Fallback conversion or OCR for resumes that fail native extraction
- Real production model installation and benchmarking on 8 GB hardware
- Real llama.cpp or Ollama deployment validation with the target 3B 4-bit model
- Prompt builder and response validation layer
- User controls to choose which resume types to include
- Output review workflow and version history for generated letters

## Immediate Implementation Sequence
1. Add file-based cover-letter storage in `Assets`.
2. Add fallback conversion or OCR for documents with poor native extraction.
3. Install and benchmark the default 3B 4-bit local model on 8 GB hardware.
4. Add a dedicated prompt builder for cover letters.
5. Add output review and save/export flow.
