---
description: Implement a new feature end-to-end (spec → plan → code → tests → commit)
argument-hint: <feature description> [details]
---

# Task: implement feature: ${1:-<feature>} ${@:2}

## BEFORE TOUCHING ANYTHING
- Read the relevant source code and existing patterns first — don't guess
- Clarify the acceptance criteria: what does "done" mean, and how do we verify it?
- If the feature spans >1 file or touches behavior: plan first, then code

## DURING
- Follow existing conventions (naming, structure, libraries already in use)
- One step at a time: implement, then verify each piece
- Add or update tests for the new behavior

## BEFORE DELIVERING
- Run the test suite / lint / typecheck — nothing reported as done without being observed
- `git diff` reviewed: scope = the feature + its docs, nothing more
- Update docs if behavior or config changed

## DELIVERABLE
- What was implemented, how it was verified (real command output), and the commit
