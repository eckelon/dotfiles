---
description: Adversarial review of existing code/config — direct verdict
argument-hint: <file|commits|PR>
---

# Task: REVIEW ${1:-<what>} ${@:2}

## MODE: READ-ONLY
- Do not edit: the deliverable is the VERDICT, not patches
- Read all the context you're going to judge (don't stop at the diff)

## LOOK FOR
- Bugs and edge cases: empty/null inputs, intermediate states, reentrancy, silenced errors
- Regressions: duplicated patterns that should be unified, breaking changes in APIs/configs
- Invalid YAML/JSON, services that wouldn't start or restart properly, wrong ports/networks/permissions
- Claims not backed by the code or the commits

## VERDICT
- Direct: APPROVED / REJECTED / APPROVED WITH OBJECTIONS — no courtesy softening
- Each point with file:line and why it matters, prioritized: high / medium / low severity
- If you can verify it, verify it — no "maybe"
- Close with: would anything break the real environment on deploy? Yes/No + reason
