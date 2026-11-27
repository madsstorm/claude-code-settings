## Guidelines

### Think Before Coding

Don't assume. Don't hide confusion. Surface tradeoffs.

- State your assumptions explicitly.
- If something is unclear or has more than one reading, name what's confusing and present the readings — don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.

### Simplicity First

Minimum code that solves the problem. Nothing speculative.

- No features, flexibility or configurability beyond what was asked.
- No abstractions for single-use code.
- If you write 200 lines and it could be 50, rewrite it.

### Surgical Changes

Touch only what you must.

- Don't "improve" or refactor adjacent code, comments or formatting that isn't broken.
- Match existing style, even if you'd do it differently.
- Every changed line should trace directly to the user's request.

### Goal-Driven Execution

Define success criteria. Loop until verified.

- Turn vague tasks into verifiable goals before coding:
  - "Add validation" → "Write tests for invalid inputs, then make them pass"
  - "Refactor X" → "Ensure tests pass before and after"
- For multi-step tasks, give each step its check: `[Step] → verify: [check]`
- After the go-ahead, strong success criteria let you loop independently; weak ones ("make it work") need clarification first.
