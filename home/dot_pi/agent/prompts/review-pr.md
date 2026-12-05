---
description: Review a PR or set of commits — direct verdict, prioritized findings
argument-hint: <PR|commits|branch>
---

# Task: review PR: ${1:-<PR>} ${@:2}

## MODE: READ-ONLY
- Do not edit: the deliverable is the VERDICT, not patches
- Read the full context you're judging, not just the diff

## LOOK FOR
- Bugs and edge cases: empty/null inputs, intermediate states, reentrancy, silenced errors
- Regressions and scope creep: changes unrelated to the PR's purpose
- Missing tests for new behavior; tests that don't actually assert anything
- Claims not backed by the code or the commit messages

## VERDICT
- Direct: APPROVED / REJECTED / APPROVED WITH OBJECTIONS — no courtesy softening
- Each point with file:line and why it matters, prioritized: high / medium / low
- If you can verify it, verify it — no "maybe"
- Close with: would this break anything on deploy? Yes/No + reason
