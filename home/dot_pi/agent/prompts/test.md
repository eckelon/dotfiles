---
description: Run the test suite and fix failures
argument-hint: <project|command>
---

# Task: ROL-TEST ${1:-the repo suite} ${@:2}

## FIRST
- Locate the suite: `rg -l "go test|pytest|npm test" --glob "*.{py,go,json,toml,yml,yaml}"` in the project
- Run the FULL suite before touching anything (baseline: what was already failing?)

## DURING
- One failure at a time: reproduce, isolate the cause (read the code), fix in the repo
- After each fix: rerun the individual test, then the suite
- No skips or silenced tests to make them pass

## DELIVERABLE
- Baseline → final: how many tests, how many failed, which remain (if any)
- For each fix: root cause + change + evidence (test output)
- Tests still failing: listed explicitly, not hidden
