# Job Import Checklist

## Quality Bar
- deterministic parsing first
- explicit preview before commit
- no silent overwrite of user content
- graceful fallback when extraction is weak or blocked
- fixture-based tests for provider logic and parsing

## Implementation Order

### Slice 1: Foundations
- [x] Add `ImportedJobPosting`
- [x] Add `JobImportError`
- [x] Add `ImportedFieldSet` for selective overwrite on update
- [x] Add `JobImportClient`
- [x] Add provider detection for Greenhouse, Indeed, and LinkedIn
- [x] Add provider-detection tests

### Slice 2: Import Pipeline Skeleton
- [x] Add `HTMLJobImporter`
- [x] Add user-agent and fetch configuration
- [x] Route supported URLs to provider parsers
- [x] Return explicit unsupported / blocked / parse errors

### Slice 3: Greenhouse
- [x] Add Greenhouse parser
- [x] Add Greenhouse fixture tests
- [x] Confirm create-new import flow baseline

### Slice 4: Review UI
- [x] Add `Import from URL` entry point in Applications list
- [x] Add `Import from URL` entry point in Application detail
- [x] Add import review sheet
- [x] Add create-new and update-current actions

### Slice 5: Indeed
- [x] Add Indeed parser
- [x] Add Indeed fixture tests

### Slice 6: LinkedIn
- [x] Add LinkedIn parser
- [x] Add LinkedIn fixture tests
- [x] Add stricter blocked / degraded behavior

### Slice 7: App Integration Polish
- [x] Add `AppStore` create-from-import and update-from-import methods
- [ ] Optionally trigger keyword extraction after successful import
- [x] Add weak-extraction warnings
- [x] Add manual fallback messaging

## Remaining Launch Work
- [ ] Run manual QA against supported-provider create-new and update-existing flows
- [ ] Run manual QA against unsupported-source, blocked-fetch, and weak-import recovery
- [ ] Record import evidence in `docs/versions/V1/QA_MATRIX.md`

## Done Means
- supported URLs can create or update applications in the common case
- unsupported or blocked imports fail clearly
- imported applications work with the current AI workflow without manual cleanup in the common case
