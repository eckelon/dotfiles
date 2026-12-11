# pi-config agent context

Shared, public configuration for the pi coding agent with the API provider.
Everything here is intentional and verified — read before you touch.

## Rules

- **EVERYTHING in English.** All repo content, docs, comments, commit messages — always in English. Do not write any text that is not English in this repo. Never.
- **Never edit `~/.pi/agent/*.json` directly**: edit this repo and apply with `chezmoi apply ~/.pi/agent` (repo wins). The personal files that stay local and are never versioned: `models.json` (your provider catalog) and `auth.json`. `settings.json` is fully tracked — including `defaultProvider` / `defaultModel` / `theme` (2026-08-28: reality check; they had been in the repo since the first commit). If you changed the live config, version it back here (`chezmoi re-add`).
- **No team repo (2026-12-05)**: `~/Development/software-team` no longer exists, so its `scripts/sync.sh` is gone too. The team files it used to install — `agents/` and `prompts/` — are now **tracked here** (chezmoi-managed, repo wins); `skills/` and `rules/` are still local and unversioned. The `orchestrator.md` `argument-hint` must keep its YAML value quoted — an unquoted `:` inside `<mode: ...>` breaks pi's frontmatter parser. Personal files that stay local and are never versioned: `models.json` and `auth.json`.
- **MCP (2026-12-05)**: the dead `context-mode` server entry is out of `~/.pi/agent/mcp.json` — it pointed at a `cli.bundle.mjs` the package no longer ships, which raised `context-mode: failed: MCP connection closed` on every start. `~/.context-mode` and `mcp-cache.json` were stale leftovers and are deleted too. `mcp.json` itself stays: the only server left is `logseq` (`http://127.0.0.1:12315/mcp`), and pi's built-in MCP extension reads that file whenever it exists. Where MCP *is* used, config still lives in `~/.pi/agent/mcp.json` (`mcpServers` + adapter `settings`): personal machine runs `pi-mcp-adapter` with the built-in disabled via `"extensions": ["-builtin:mcp"]`, work machine dropped the adapter and the built-in serves MCP (2026-11-14) — those two switches always move together (verified 2026-10-19), or you end up with two gateways or none. The settings template decides this per machine: both `pi-mcp-adapter` and `"extensions"` are emitted only when the host is neither `homelab` nor `is_work`.
- **Truncation gotcha**: pi defaults `maxTokens` to 16384 when a model doesn't declare it (provider-composer.js) — long answers get cut exactly at 16384 (`stopReason: length`). Every model must declare `maxTokens` in your local `models.json` (e.g. 65536).
- **Provider limits (measured, not guessed)**: `contextWindow` in your local `models.json` should reflect the real limits so auto-compact fires before the provider cuts, not marketing numbers.
- **The provider cuts the first call after a model switch** with a huge session (~194k input, cold cache): `stopReason: length, out=1`. This is provider-side under load, not a config bug. Auto-compact (`compaction.enabled: true`, `reserveTokens: 70000`) rescues the session via `isContextOverflow`.
- **Model routing removed (2026-08-23)**: the `por-tarea` router (`@kylebrodeur/pi-model-router`) and its config were deleted — the user does not use it. Model selection is direct: `defaultModel` in `settings.json` for interactive, explicit `provider/model` refs in agents. Do not reintroduce a router unless the user asks.
- **Agents (2026-08-15)**: engineer and devops on the default (uncapped score) model, with `-deepseek` variants for hard rounds; architect, QA and ux-ui on the paid model. Pins live in the agent definitions, not here — names intentionally omitted from this public repo.
- **NEVER edit third-party package code** under `~/.pi/agent/npm/node_modules/` (or any extension package). It is reinstalled on updates and every manual edit is lost; if a bug lives there, work around it with config or report it. This is a hard rule (user, 2026-08-07).
- **context-mode removed (2026-12-05)**: the `npm:context-mode` package was dropped from `packages` because it hooked every tool result, indexed the large ones into `~/.context-mode/context.db` and handed the model a `ctx_search` pointer instead of the output — it truncated results that were actually requested. It never held agent memory: its index had zero anchors. `~/.context-mode` is deleted (run `rm -rf ~/.context-mode` on any machine that still has it). Its `ctx_*` tools are gone; the native replacements are `codemode` (enabled for every session by `"defaultTools": ["+codemode"]` — it is off by default, and before this only the MCP extension switched it on), `bash` output truncation with `full_output_path`, `subagent` for isolated context, and sessions + compaction for continuity. Agent frontmatters now declare `codemode`, not `ctx_execute`.
- **Before touching `~/.pi/agent`**: check for parallel agents that might overwrite config (e.g. other AI editors).

## Removed packages

- **pi-safe-compact (removed 2026-10-04)**: it makes every subagent child process (`pi --mode json -p --no-session`, as spawned by the subagent extension) exit silently with 0 turns — subagents return "(no output)" and do nothing. Verified by bisecting every installed package; still broken in v0.6.5 with pi 1.0.2. Re-enable only after the package fixes `--no-session` compatibility. Core auto-compaction (`compaction.enabled` in settings.json) is unaffected — that's pi's built-in, not this package.

## Verification

| What changed | How to verify |
| --- | --- |
| JSON config | `python3 -m json.tool <file>` + `pi --list-models` |
| Sync | `diff <repo>/<file> ~/.pi/agent/<file>` |

## Memory

No agent memory system. Persistent design decisions live in README.md or this file —
cross-session continuity comes from pi sessions (`/resume`) and compaction.

## Radius disabled (2026-12-11)

Radius (Earendil's gateway; `radius.pi.dev`) is not used and must not show up. There is no
"disable provider" switch in pi — the built-in provider and the "Sign in with Radius" entry in
`/login` are compiled in, so the achievable state is:

- `radiusIntroShown: true` — kills the Pi→Radius 3D morph that plays once on a fullscreen start
  (the only piece that appeared without asking).
- `sessionShareDestination: "gist"` — `/share` never uploads to Radius, not even via `auto`.
- No `radius` credential in `auth.json` (only the `default` provider in `~/.pi/agent`, only `nan`
  in `~/gentle/agent`), so no Radius models are listed and `/bug` offers the zip export.

Do not `/login radius` and do not add a `radius` MCP server to `mcp.json`; either would bring the
provider back into the model and tool lists. `~/gentle/agent/settings.json` (gentle-shell's home,
not chezmoi-managed) carries the same two keys by hand.
