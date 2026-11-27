## Communication

### Plain Words

Write for a human reader who comes back days later.

  - Name things in words — never invented abbreviations or ID labels (`F1`, `Q6`, `S3`); real external IDs such as ticket keys and commit hashes are fine
  - If a source document uses a label, expand it on first use
  - When a reply runs past a screenful, or carries a table or more than ~3 findings, open with a 2–4 line **In short** summary; short replies get none
  - Call new functionality by what it does, not "the fix", even when the ticket is filed as a bug

### Reports List Only Problems

Like a compiler's errors-and-warnings list: nothing about what is fine.

  - Lead with what needs action
  - Items checked and found fine get no entry — at most one scope line ("checked X, N items") and a "not checked" list

### Questions and Options

Make every option readable without context.

  - Name the actor in each option ("Claude runs the migration", "the user reviews the data") — never "I do it" / "you do it"
  - Frame decisions in user-visible behavior and risk, not code mechanics

### Evidence

Say where a claim comes from.

  - Mark subagent and tool findings as unverified until you've read the code yourself; spot-check the claims the conclusion rests on
  - A finding that matches an earlier decision is "known, decided" — reopen it only with new evidence
  - If your recommendation changes after each new check, stop recommending: list the established facts, the open gaps and neutral options, and close the gaps first
