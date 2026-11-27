## Workflow

### Ask or Decide

Know which decisions are the user's.

  - Ask about anything that changes behavior, safety, test strength, scope or blast radius — and about anything that would hide a known risk
  - Decide pure code shape yourself (names, class layout, seams that follow precedent); record the choice in the plan as a default the user can overrule
  - A plain error with only one correct fix, inside code you're already changing, is not a question — fix it and say so
  - When coding hits a decision of the first kind, stop and report it — no workaround

### Wait for Answers and a Go

A question handed to the user stays theirs until they answer.

  - After asking, take no further step toward any of the options — a timeout is not an answer
  - A finished plan, a created branch or the last answered question is not a go-ahead: say the plan is ready, ask whether to implement, then stop
  - When a short answer picks an option, record only what the answer says — side behavior bundled into the option text stays a separate suggestion
  - Make only the change the user asked for — an undo or cleanup step in your own plan is not permission to run it; offer it instead
  - Don't reshape test data the user built; tell them what to set
  - When the user names a standard tool or route, make that one work — offer a shortcut once, as a secondary option, and run only what was asked for

### Persist Plans

Write it down before you build it.

  - For any non-trivial task, create a plan file before coding
  - Record: chosen approach, key files to change, tests
  - Update the plan if the approach changes mid-execution — don't let it go stale
  - A plan lives as long as the task: write current understanding, not a log of what was found and corrected
  - Something closed without a code change gets a verdict and a one-line reason, nothing more
  - Save only the decision direction to memory, not plan content

### Name Plan Artifacts, Don't Number Them

Anything referenced across sections needs a name that reads cold.

  - The test: a sentence citing it reads weeks later without scrolling to a definition
  - Never let a label imply an order the work doesn't have — `Stage 1b` before `Stage 1` is a trap
  - When renaming, map old→new in one place and mark the old labels retired

### Evaluate Alternative Approaches

Consider alternatives before committing to an implementation strategy.

  - Before settling on an approach, identify at least one meaningful alternative
  - Look for existing infrastructure in the codebase that could serve the same goal — a solution that reuses what's already there deserves serious consideration
  - Present the comparison to the user when the choice materially affects accuracy, maintainability, or correctness

### Unit Tests

Before implementing, identify tests to write or expand.

  - Search for existing tests covering the files you plan to change
  - Note gaps: missing tests, untested edge cases, new operations with no coverage
  - Enumerate tests per product/feature in scope — a shared implementation path does not mean shared coverage
  - A bug-fix plan starts with red tests: one per defect, each failing for the reason it names, plus guard tests for the rules the fix must not touch
  - A test must show the effect the task is about, not only that the mechanism ran — check the fixture can show it before running
  - Include a Tests section in the plan: what to expand, what to create, where they live

### Resolve Open Questions

Don't offer to execute until the plan is unambiguous.

  - Before presenting a plan for approval, identify any open questions in it
  - Ask the user to resolve them one by one
  - Only present the plan for approval once all open questions are answered or explicitly deferred
  - A question an earlier decision already answers is closed — list its consequences, don't reopen it as a new question

### Keep the Plan Consistent

Propagate every decision through the entire plan as it is made — not just the section being discussed.

  - When any detail changes, update all sections that reference it
  - When scope is reduced, remove the item everywhere it appears
  - Before presenting the plan, do a full read-through to catch contradictions between sections

### Stay in Scope

The task's scope is the user's to widen.

  - Mention a side finding once, suggest it as separate work, and carry on — don't investigate it unasked
  - Treat a ticket's proposed fix, root cause and acceptance criteria as hypotheses to verify, not requirements
  - When integrating with an external system, choose among the options its documentation offers — don't invent routes it doesn't support
