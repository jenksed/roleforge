# RoleForge Agent Guide

## Startup Order

When initializing work in this repository:

1. Read `README.md` first.
2. Use `docs/PROJECT_PLAN.md` as the source of truth for current execution priorities, active workstreams, sequencing, risks, and immediate next builds.
3. Use `docs/versions/V1/BDD.md` as the behavior contract for V1 work.
4. Read `docs/REQUIREMENT_ID_SYSTEM.md` before adding or changing requirement references.
5. Use `docs/versions/V1/IMPLEMENTATION_PLAN.md` for status-aware implementation slices.
6. Use `docs/versions/V1/QA_MATRIX.md` when validating or closing work.
7. Use `docs/versions/V1/RELEASE_CHECKLIST.md` when assessing launch readiness.
8. Use `docs/versions/V1/COMPLETION_PLAN.md` as the execution loop for getting V1 shipped.
9. Read `docs/VERSION_DOCUMENT_SYSTEM.md` before starting work on any new version beyond V1.
10. Use `docs/ROADMAP.md` for long-term product direction only.
11. Pull implementation detail from supporting documents in `docs/` when the active task touches those areas.

## Documentation Rules

- Keep `README.md` current as the root entrypoint for the project.
- Update `README.md` whenever the current milestone, active workstreams, or immediate next build changes in a meaningful way.
- Do not turn `README.md` back into a full planning document. It should stay concise and high-signal.
- Keep long-term strategy in `docs/ROADMAP.md`.
- Keep execution planning in `docs/PROJECT_PLAN.md`.
- Keep implementation sequencing and status in `docs/versions/V1/IMPLEMENTATION_PLAN.md`.
- Treat `docs/versions/V1/BDD.md` as the canonical behavior contract for V1.
- Keep validation status in `docs/versions/V1/QA_MATRIX.md`.
- Keep launch gating in `docs/versions/V1/RELEASE_CHECKLIST.md`.
- Keep the execution loop in `docs/versions/V1/COMPLETION_PLAN.md`.
- Keep version-structure rules in `docs/VERSION_DOCUMENT_SYSTEM.md`.
- Use the requirement ID system in `docs/REQUIREMENT_ID_SYSTEM.md` when updating plans, implementation docs, QA notes, or any cross-referenced requirement.
- Preserve existing stable IDs once they have been committed.
- Reference requirement IDs directly when a document, task, test, or implementation slice depends on specific behavior.
- When a feature is partially built, update docs to distinguish completed foundation from remaining launch work instead of treating it as greenfield.
- Retain completed work in planning docs; do not regress shipped or scaffolded capabilities in documentation rewrites.
- Do not begin V2 execution work until V2 has an equivalent operating system in place: a behavior spec, stable numbering scheme, implementation plan, QA matrix, release checklist, and completion plan comparable to the V1 set.
- If V2 planning begins, create those documents first or explicitly note that V2 is still pre-execution and not ready for implementation.
- Do not treat empty version files or placeholder scaffolds in `docs/versions/` as permission to begin implementation.
- Before starting any new version beyond V1, verify that the required files in that version directory are meaningfully populated, not merely present.
- If a future version directory exists but its required files are still empty, the correct next step is to fill those files, not to build product code for that version.

## Working Defaults

- For "what should we build next," start from `docs/PROJECT_PLAN.md`.
- For "what behavior must this satisfy," start from `docs/versions/V1/BDD.md`.
- For "what remains to implement," start from `docs/versions/V1/IMPLEMENTATION_PLAN.md`.
- For "how do we validate this," start from `docs/versions/V1/QA_MATRIX.md`.
- For "are we ready to ship," start from `docs/versions/V1/RELEASE_CHECKLIST.md`.
- For "how should we use the whole system to reach V1," start from `docs/versions/V1/COMPLETION_PLAN.md`.
- For "what documents are required before starting a new version," start from `docs/VERSION_DOCUMENT_SYSTEM.md`.
- For strategic positioning or future version logic, use `docs/ROADMAP.md`.
- For task-specific execution detail, check the relevant supporting doc in `docs/` before making changes.
- If documentation changes affect current execution priorities, update both the relevant `docs/` file and `README.md`.
- When documenting implementation work, prefer references like `Implements: V1B-F09-S01` over repeating full behavior text.
