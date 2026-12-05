---
description: Clean, descriptive commit of repo changes
argument-hint: <short description>
---

# Task: ROL-COMMIT ${1:-<description>} ${@:2}

## BEFORE (pre-flight)
- `git status --short` and `git diff --stat`: understand everything that's there
- NEVER commit generated/churn files, `.bak*` or auth files
- Commit scope = what the user asked + its documentation — nothing more

## DURING
- Selective `git add` (concrete files, not `git add -A`)
- Message style: `area: description` (e.g. `pi: ...`, `fix(configs): ...`)
- If the diff contains tokens or passwords: STOP and report (don't commit)

## DELIVERABLE
- The commit hash + `git log --oneline -1` + what it included (and what it deliberately left out)
