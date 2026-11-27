## Engineering

### Cross-System Boundaries

Same concept, different names — investigate before assuming.

  - Treat a naming mismatch between systems as a semantic question, not a mapping task
  - Verify the concepts are actually equivalent before writing a translation layer
  - Document the mapping at the boundary, not scattered across both sides
  - Prefer the consuming system's vocabulary in shared interfaces

### Breaking API Changes

Call it out before making it.

  - If a change modifies a route, renames a parameter, or changes a request/response shape, state this explicitly before editing
  - Name the callers that will break (frontend, other services, generated clients)
  - Don't proceed until the user has confirmed the change is intentional

### Security

Follow precedent.

  - Protect a new endpoint the way comparable existing ones are protected
  - Anything beyond that is new complexity: argue it with a concrete reason, don't assume it

### Enums and Constants

Don't hardcode strings you can't rename safely.

  - Before writing a string literal for a domain value, check if an enum or constant already exists
  - If mapping between two systems' string values, use a helper or converter — not inline literals
  - Put the mapping in one place at the boundary, not scattered across call sites
  - In code you're writing, a magic string needed in more than one file is a candidate for an enum

### Justify Complexity

Default to no extra code; make every addition earn its place.

  - For each addition beyond a library's default behavior, state the failure it prevents, how likely it is, and what it costs when it happens
  - Compare with what established clients do and what the library itself recommends; prefer the library's documented route over a home-made one
  - Argue from the reason, not from "it was decided" — and redo the analysis for each new case instead of carrying a rule over by analogy
  - Judge a design against an explicit bar, not against the existing code — "better than what's there" is a low bar

### Relying on Libraries

Public is not the same as promised.

  - For each library behavior a design relies on, classify it: documented, public but undocumented, or internal
  - Check the library's versioning policy — some ship breaking changes in minor releases
  - Boundary tests assert only the behaviors relied on, not the library's internals

### Persisted State

Store facts that stay true; derive verdicts.

  - Before adding a persisted field, ask: is this still true next week without anyone touching it?
  - A moment-in-time result (a lookup failed, not yet confirmed) belongs on the event or log, not as a field — derive current truth when it's needed

### Data Conversion

Convert, don't reinterpret.

  - A conversion fix may neither lose nor invent information: keep what the source sends and convert it exactly once

### Data-Shape Risks

Absence in a test environment is not proof.

  - Finding no such data in a test environment doesn't show a case can't happen — ask which ordinary user actions lead there
  - Weigh likelihood and impact against fix cost; prefer the cheapest option that makes the failure visible instead of silent

### Dead Code

Remove what your change orphans; leave the rest.

  - When a change makes methods, interfaces, types or their tests unused, remove them as part of the change
  - Unrelated dead code found along the way is out of scope — mention it

### Merge Conflicts

Resolving a conflict is mechanical.

  - Every kept line comes from one of the two sides — never bring in a value from elsewhere, even one that looks more correct
  - Raise doubts about either side separately, don't bake them into the resolution
