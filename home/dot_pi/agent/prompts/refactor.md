---
description: Refactor code or config without changing behavior
argument-hint: <goal|file> [details]
---

# Task: refactor ${1:-<goal>} ${@:2}

## BEFORE TOUCHING ANYTHING
- Read ALL the code/file to refactor + its dependencies (imports, callers, related configs)
- Define the expected outcome: SAME behavior, better structure
- Does it follow the rest of the repo's patterns? (look at neighboring projects/services)

## DURING
- Small incremental changes with verification after each (no big-bang rewrite)
- Keep compatibility (same paths, same env vars, same output format) unless the plan says otherwise

## BEFORE DELIVERING
- Verify behavior did NOT change (same output with same inputs, `docker compose config -q`, lint/typecheck if applicable)
- `git diff` reviewed — no changes that don't belong to the refactor
- Docs describing the refactored thing → update (docs match reality)

## DELIVERABLE
- What was refactored, why, and the verification of identical behavior
