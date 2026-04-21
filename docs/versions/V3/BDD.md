# RoleForge V3 Behavior Spec - Persona Engine

> See [ROADMAP.md](/Users/joshuajenks/Projects/RoleForge/docs/ROADMAP.md) for long-term direction and [docs/versions/V2/BDD.md](/Users/joshuajenks/Projects/RoleForge/docs/versions/V2/BDD.md) for the previous version's contract.

## 1. Purpose

This document defines the V3 behavior contract for the "Persona Engine."

V3 goal:
Transform personas from useful profile containers into a robust multi-lane professional identity system that reduces cognitive switching and improves positioning.

## 2. V3 Product Rules

- `V3B-R01` Personas must represent distinct professional "lanes" (e.g., "Engineering Manager" vs. "Staff IC").
- `V3B-R02` Evidence (bullets) and templates should be able to be scoped to specific personas.
- `V3B-R03` Persona-specific positioning (Value Proposition, Core Narrative) must guide AI tailoring.
- `V3B-R04` Context switching between personas in the UI must be seamless and affect all related workflows.
- `V3B-R05` Lane switching **filters** the application list — other-lane applications are hidden by default, not reordered. The user is in a mode, not a view.
- `V3B-R06` The escape hatch from lane filtering must be persistently visible and immediately accessible. Filtering must never feel like a trap.
- `V3B-R07` New persona fields introduced in V3 must decode gracefully for existing personas — default to empty strings or nil. No existing persona should break or lose data after a V3 upgrade.

## 3. V3 Scope

In scope:
- `V3B-SCP01` expanded persona model with positioning metadata (Value Prop, Core Narrative, Target Seniority, Target Lane)
- `V3B-SCP02` persona-scoped template library
- `V3B-SCP03` persona-aware tailoring defaults (tone, emphasis)
- `V3B-SCP04` "Lane Guidance" based on persona-specific keyword targets
- `V3B-SCP05` sidebar-level persona context switching with application list filtering

Out of scope:
- `V3B-OOS01` public-facing "Portfolio" pages
- `V3B-OOS02` automated persona creation from social profiles
- `V3B-OOS03` collaborative or team-based persona sharing

## 4. V3 Quality Bar

- `V3B-QB01` Switching lanes never causes data loss for any persona or application.
- `V3B-QB02` Existing personas without V3 positioning fields remain fully functional after upgrade.
- `V3B-QB03` "Show All Lanes" always exposes all applications — lane filtering is never a trap.
- `V3B-QB04` Scoped templates never silently break applications that were created before scoping was added.
- `V3B-QB05` AI drafting that uses persona positioning surfaces that positioning as inspectable context, maintaining V2 provenance continuity.

## 5. P0 - Must Ship For V3

## [V3B-F01] Multi-Lane Positioning

Priority: `P0`

### [V3B-F01-S01] Personas store explicit Value Propositions and Core Narratives

Given a persona represents a specific career lane
When the user defines the persona
Then they should be able to enter a "Value Proposition" and "Core Narrative" distinct from other personas
And these fields should provide high-level anchoring for AI drafting

### [V3B-F01-S02] Target Seniority guides fit analysis

Given a persona has a defined "Target Seniority" (e.g., "Staff Engineer")
When an application is linked to that persona
Then RoleForge should use this level as a signal during job fit analysis and resume review

### [V3B-F01-S03] Existing personas surface a one-time positioning nudge

Given a user upgrades from V2 and has existing personas without positioning fields
When they open a persona that has no Value Proposition or Core Narrative
Then the persona detail view shows a one-time prompt to complete the positioning fields
And this nudge does not block access to the persona or any existing functionality
And it does not reappear once the user has dismissed it or filled the fields

## [V3B-F02] Scoped Resources

Priority: `P0`

### [V3B-F02-S01] Templates can be scoped to a specific persona

Given a user has multiple personas
When they create or edit a template
Then they should be able to restrict that template to a specific persona
So it only appears in the workflow for applications linked to that persona

### [V3B-F02-S02] Evidence bank filtering by persona

Given a user is searching for relevant evidence (bullets)
When a persona context is active
Then RoleForge should prioritize or filter the bullet bank based on the active persona's tags and lane context

### [V3B-F02-S03] Scoped templates do not break existing applications

Given an application was created before a template was scoped to a different persona
When the user views that application
Then the previously applied template remains visible and functional
And the application record is not silently altered by the retroactive scoping change

## [V3B-F03] Persona Context Switching

Priority: `P0`

### [V3B-F03-S01] Sidebar lane switching filters the application list

Given the user is working in a specific professional lane
When they switch the active persona in the sidebar
Then the application list is filtered to show only applications linked to that persona
And templates in the application workflow are scoped to that persona
And dashboard metrics reflect that lane's data only

### [V3B-F03-S02] Application creation defaults to active persona

Given a persona is selected as the "Active Lane"
When the user creates a new application
Then that application automatically inherits the active persona context

### [V3B-F03-S03] "Show All Lanes" toggle is always accessible

Given an active lane filter is applied and applications from other personas are hidden
When the user wants to see all applications
Then a "Show All Lanes" control is persistently visible in the application list
And activating it reveals all applications regardless of persona
And the label clearly communicates that the current view is lane-filtered, not the full record

### [V3B-F03-S04] Active lane indicator is visible when filtering

Given an active lane filter is applied
When the application list is displayed
Then a visible label or badge shows the user which lane is active and that filtering is on
So they understand why applications from other lanes are not visible

## [V3B-F04] Fit-Aware Tailoring

Priority: `P0`

### [V3B-F04-S01] Persona-specific tone and emphasis defaults appear in AI prompts

Given a persona has defined "Tone" or "Emphasis" preferences (e.g., "Highly Technical" vs. "Strategy Focused")
When drafting materials
Then these preferences are automatically applied as system constraints in addition to template instructions

### [V3B-F04-S02] Value Proposition is surfaced as inspectable context in drafts

Given a draft was generated with a persona's Value Proposition as a framing anchor
When the user reviews the draft
Then the active persona's Value Proposition is visible in the draft context summary
So the user can verify that the correct lane positioning was used

## 6. P1 - Strongly Recommended

## [V3B-F05] Lane Gap Analysis

Priority: `P1`

### [V3B-F05-S01] System identifies missing evidence for a specific lane

Given a persona has target keywords and a value prop
When the user reviews their "Bullet Bank"
Then RoleForge should identify gaps in the lane (e.g., "Your Executive persona needs more 'Budget Management' bullets")
Using lexical matching against the persona's target keywords rather than AI inference

## 7. V3 Definition Of Done

- `V3B-DOD01` All P0 behaviors are implemented and verified.
- `V3B-DOD02` Templates can be successfully scoped and filtered by persona without breaking existing applications.
- `V3B-DOD03` Active lane switching in the sidebar filters the application list, the active lane indicator is visible, and the Show All Lanes escape hatch is accessible.
- `V3B-DOD04` AI drafting uses persona Value Proposition as a grounding anchor, and that positioning is visible in the draft context summary.
- `V3B-DOD05` Existing personas without V3 fields remain fully functional after upgrade — migration is verified by a snapshot round-trip test.
