---
description: Fix a bug (reproduce → isolate → fix → verify)
argument-hint: <bug description|symptom>
---

# Task: fix bug: ${1:-<bug>} ${@:2}

## BEFORE TOUCHING ANYTHING
- Reproduce the bug FIRST and capture evidence (exact error, failing input)
- Read the code path involved — no guessing, no drive-by fixes

## DURING
- Isolate the root cause (not the symptom) with the evidence you captured
- One change at a time; verify after each change
- Check for duplicate occurrences of the same pattern elsewhere (same bug, different file)

## BEFORE DELIVERING
- The original reproduction no longer fails (new evidence, real command)
- Run the relevant tests — a fix that breaks tests is not a fix
- `git diff` reviewed: scope = the bug + its docs, nothing more

## DELIVERABLE
- Root cause (not the symptom), the fix, and evidence the bug doesn't reproduce
