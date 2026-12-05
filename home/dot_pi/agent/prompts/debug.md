---
description: Debug a failure or symptom
argument-hint: <symptom|service>
---

# Task: debug ${1:-<symptom>} ${@:2}

## BEFORE TOUCHING ANYTHING
- Read the service's code/config first (compose, systemd, AGENTS.md of the repo) — don't guess
- Reproduce the failure and capture evidence (exact error message, command output)

## INVESTIGATE (isolate before touching)
- Logs: `journalctl -u <service> -n 50 --no-pager`, `docker logs <container> --tail 50`
- Status: `systemctl status <service> -l --no-pager`, `systemctl is-active`
- Hypotheses prioritized by evidence, NOT intuition without data
- If it might be a config issue: `git diff` of the repo (did something change recently?)

## DURING
- Always fix in the repo, sync with `cp`, restart the service
- One change at a time — verify after each change, don't accumulate
- If the fix isn't trivial, document BEFORE/AFTER

## BEFORE DELIVERING
- The original symptom no longer fails (new evidence)
- Verification: `systemctl is-active`, logs without the error, real functional test
- Does the fix leave something documentable? → update AGENTS.md/plan doc if behavior changes
- `git status` + descriptive commit

## DELIVERABLE
- Root cause (not the symptom), the fix, and evidence the failure doesn't reproduce
