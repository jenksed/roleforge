# Job Import Plan

## Goal
Allow RoleForge to import a job posting from a URL instead of requiring the user to manually copy and paste the job description.

Current V1-supported sources:
- LinkedIn job posts
- Indeed job posts
- Greenhouse-hosted job posts

## Current Status

Implemented baseline:
- provider detection for Greenhouse, Indeed, and LinkedIn
- provider-specific parsers and normalized import models
- create-new and refresh-existing import entry points
- review-before-commit UI with confidence states and duplicate warning
- manual fallback path that preserves the pasted URL
- provider-aware failure messaging for unsupported, blocked, and broken imports

Remaining release work:
- manual QA across supported-provider create/update flows
- manual QA across unsupported-source, blocked-fetch, and weak-import recovery paths
- any provider hardening found during QA against real-world pages

## Why This Belongs In V1
This is a workflow-completion feature, not an intelligence feature.

It removes one of the worst pieces of friction in the current app:
- find a job post
- copy title
- copy company
- copy description
- paste everything into a new application

That is core application packaging work, so it belongs in `V1`, alongside `Templates`, attachments, and general workflow polish.

## Product Scope

### In scope for first release
- Paste a supported job URL into RoleForge
- Detect the source provider
- Fetch and parse the page
- Normalize the result into:
  - role title
  - company name
  - source URL
  - cleaned job description
- Let the user either:
  - create a new application from the imported posting
  - refresh the title / company / description on an existing application
- Show a clear import result or failure state

### Out of scope for first release
- Browser extension support
- Bulk imports
- Login-gated scraping workarounds
- Auto-applying or submission automation
- Background sync against changing job pages
- AI summarization as a substitute for extraction

## UX Entry Points

### Primary entry point
`Import from URL` now exists in the Applications area.

Implemented placements:
1. A button near the `New Application` flow in the applications list toolbar.
2. A button in the application detail `Role` section to import into the current draft.

### User flows

#### Flow A: Create new application from URL
1. User clicks `Import from URL`.
2. User pastes a LinkedIn, Indeed, or Greenhouse job URL.
3. App validates the URL and identifies the provider.
4. App fetches and parses the job page.
5. App shows a small review sheet with:
   - source
   - title
   - company
   - imported description preview
6. User confirms creation.
7. App creates a new `ApplicationRecord` and selects it.

#### Flow B: Refresh current application from URL
1. User opens an existing application.
2. User clicks `Import from URL`.
3. User pastes a supported URL.
4. App parses the posting.
5. User chooses whether to replace:
   - title
   - company
   - job description
   - link
6. App updates the current record and refreshes extracted keywords if requested.

## Data Contract

Create a normalized import result type so the app does not care which site provided the source.

Recommended model:

```swift
struct ImportedJobPosting: Hashable, Sendable {
    enum Source: String, Hashable, Sendable {
        case linkedin
        case indeed
        case greenhouse
    }

    var source: Source
    var sourceURL: URL
    var company: String
    var title: String
    var location: String?
    var cleanedDescription: String
    var rawDescription: String?
}
```

### Why separate `cleanedDescription` and `rawDescription`
- `cleanedDescription` is what populates the application record
- `rawDescription` is useful for debugging parser quality if needed

## Current App Integration

### Existing structures to reuse
- `ApplicationRecord` already has fields for `company`, `title`, `link`, and `jobDescription`
- `AppStore` already owns creation, selection, and persistence of applications
- `ApplicationDetailView` already contains the downstream keyword extraction and AI workflows

### Current integration state
- `AppStore` can create an application from an `ImportedJobPosting`
- `AppStore` can update an existing application from an `ImportedJobPosting`
- the imported URL is stored in `ApplicationRecord.link`
- `cleanedDescription` populates `ApplicationRecord.jobDescription`
- keyword extraction is not triggered automatically in the current baseline

## Architecture

## New types

### `JobImportClient`
Single app-facing entry point for job import.

Recommended surface:

```swift
protocol JobImportClient: Sendable {
    func importPosting(from url: URL) async throws -> ImportedJobPosting
}
```

### `JobImportError`
Explicit user-facing failure reasons.

Recommended cases:
- unsupportedURL
- blockedBySite
- fetchFailed
- parseFailed
- emptyDescription

### Provider-specific parsers
Keep provider parsing isolated so site-specific breakage does not contaminate the rest of the app.

Implemented providers:
- `LinkedInJobParser`
- `IndeedJobParser`
- `GreenhouseJobParser`

### `HTMLJobImporter`
Concrete default implementation that:
1. identifies provider from the URL
2. fetches HTML
3. routes to the correct parser
4. returns normalized data

## Parsing Strategy

### Source detection
Identify provider by hostname and path pattern.

Recommended first-pass rules:
- LinkedIn: `linkedin.com/jobs/view/...`
- Indeed: `indeed.com/viewjob...` and regional Indeed variants if easy to support
- Greenhouse: `boards.greenhouse.io/...` or company-hosted Greenhouse job pages

### Fetch strategy
Use direct HTTP fetch first.

Requirements:
- follow redirects
- set a reasonable desktop user agent
- enforce timeout
- return explicit failure when the content is inaccessible

### Extraction strategy
Prefer deterministic parsing over AI extraction.

Order:
1. Look for structured metadata if available
2. Look for known site-specific containers
3. Strip HTML into readable text
4. Normalize whitespace, duplicated headings, and obvious boilerplate

### First-pass parser expectations

#### LinkedIn
Extract:
- title
- company
- description body

Reality:
- LinkedIn often changes markup and may gate content
- parser should be tolerant, but failure should degrade cleanly

#### Indeed
Extract:
- title
- company
- description body

Reality:
- Indeed pages are often accessible without login, but markup changes should be expected

#### Greenhouse
Extract:
- title
- company
- location when available
- description body

Reality:
- Greenhouse is the most stable of the three and should likely be the strongest first implementation

## Fallback Behavior

### Unsupported source
If the URL is not from a supported provider:
- show `This source is not supported yet`
- keep the pasted URL so the user can still copy from the browser manually

### Fetch or parse failure
If the site is supported but extraction fails:
- preserve the original URL
- show a provider-specific error message
- offer a manual fallback path:
  - open a new application
  - keep the URL in the `Link` field
  - let the user paste the description manually

### Partial extraction
If title and company are found but description is weak:
- do not silently create a bad application
- show the preview sheet with a warning
- require user confirmation before replacing an existing description

## Validation Rules
- URL must be valid and absolute
- provider must match a supported source
- title must not be empty
- company should not be empty unless the provider truly omits it
- cleaned description must pass a minimum content threshold

Recommended minimum content threshold:
- more than 500 characters, or
- more than 100 words

If below threshold:
- warn the user that extraction may be incomplete

## UI Spec

### Import sheet
Fields:
- URL text field
- detected provider badge
- loading state
- error state
- preview state

Actions:
- `Import`
- `Create Application`
- `Update Current Application`
- `Cancel`

### Preview block
Show:
- source
- title
- company
- optional location
- description preview
- warnings when extraction quality is low

### Existing application update controls
Provide replace toggles for:
- title
- company
- description
- link

Default behavior:
- replace link and description
- replace title and company only if the current values are placeholder-like or empty

## AppStore Methods

Recommended additions:

```swift
func addApplication(from posting: ImportedJobPosting)
func updateSelectedApplication(from posting: ImportedJobPosting, replace: ImportedFieldSet)
```

Where `ImportedFieldSet` is a small options type for selective overwrite.

## Networking and Security Notes
- This feature requires network access during import
- Do not add hidden scraping behavior beyond the user-pasted URL
- Do not store raw cookies or user credentials
- Do not attempt to bypass login walls in V1

## Testing Plan

### Unit tests
- provider detection from URL
- parsing sample LinkedIn HTML fixtures
- parsing sample Indeed HTML fixtures
- parsing sample Greenhouse HTML fixtures
- normalization and whitespace cleanup
- partial / invalid extraction handling

### Integration tests
- import creates a new `ApplicationRecord`
- import updates an existing application correctly
- overwrite rules behave as expected

### Fixture strategy
Store sanitized HTML fixtures in tests so parsers can be tested without live network reliance.

## Suggested Remaining Sequence
1. run manual QA for supported provider create-new and update-existing flows
2. run manual QA for unsupported, blocked, and weak-import recovery
3. tighten any provider-specific fallback or parsing gaps found during QA
4. record evidence in `docs/versions/V1/QA_MATRIX.md`

## Release Success Criteria
- A user can paste a supported URL and get a usable application record without manual copy-paste in the common case
- Parsing failures are explicit and recoverable
- Downstream features like keyword extraction, bullet search, resume review, and cover-letter drafting work unchanged on imported records
