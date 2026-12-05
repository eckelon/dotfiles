---
description: Read-only exploration/analysis — findings with evidence, no changes
argument-hint: <what to search or analyze>
---

# Task: EXPLORE ${1:-<what>} ${@:2}

## MODE: READ-ONLY
- Do not edit, do not run state-changing commands (restarts, config changes, installs, writes)
- The deliverable is FINDINGS with evidence, not changes

## HOW
- Concrete question → direct answer; open-ended search → brief prioritized inventory
- ALWAYS cite file:line or the command that proves it — no intuition without data
- REGLA 0 before answering: read the source code and configs first; check `git log --oneline -10` if context is recent
- If you find an out-of-scope problem: REPORT it, don't fix it

## DELIVERABLE
- Concise summary: main findings with evidence, and what you did NOT find
- Anything not verifiable without changing state: mark NO VERIFICADO
