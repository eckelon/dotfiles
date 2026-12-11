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

## gentle-shell NaN provider (2026-12-11)

Symptom that kept coming back after pi/gentle-pi updates:
`Cannot find module '@earendil-works/pi-ai/api/openai-completions.lazy'` in
`~/gentle/agent/npm/node_modules/gentle-pi/lib/nan-provider.ts`, every NaN model dead
(`stopReason: error`, 0 turns, subagents "unavailable").

Cause, measured with pi's own loader (jiti + `virtualModules`, `tryNative: false`):

- pi resolves `@earendil-works/pi-ai` for extensions through an **exact-name** alias/virtual
  module map (`@earendil-works/pi-ai`, `/compat`, `/models`, `/oauth`, `/providers/all`).
  `@earendil-works/pi-ai/api/openai-completions.lazy` is not in it, so it falls through to real
  resolution **relative to the extension file** — and the gentle prefix had no
  `@earendil-works/pi-ai` there at all. `MODULE_NOT_FOUND`.
- gentle-pi tries the lazy subpath first and falls back to `/compat` (which *is* mapped), so it
  worked by accident, and died whenever that fallback chain shifted between pi releases or when
  an npm install pruned the auto-installed peer mid-session.

Fix (both layers, so neither pi's alias map nor npm churn can break it again):

1. `~/gentle/agent/npm/package.json` declares the host's pi-ai as a real dependency:
   `"@earendil-works/pi-ai": "file:../../../.bun/install/global/node_modules/@earendil-works/pi-ai"`.
   npm symlinks it, tracks it in the lock, and drops it from prune lists. The lazy subpath now
   resolves on the first try and the `/compat` fallback is not needed. Because it is a symlink to
   the *current* global install, a `pi` upgrade automatically brings its own pi-ai — no version to
   keep in sync by hand.
2. `~/gentle/agent/settings.json` pins `"npm:gentle-pi@5.3.0"` instead of `npm:gentle-pi`, so a
   published minor can no longer trigger an npm reinstall under a running session. Bump
   deliberately: `pi install npm:gentle-pi@<new>` then edit the pin.

Repair command if the link ever disappears (verified with `npm ci`, the harshest reinstall):

```bash
npm install "@earendil-works/pi-ai@file:/home/eckelon/.bun/install/global/node_modules/@earendil-works/pi-ai" \
  --prefix /home/eckelon/gentle/agent/npm --legacy-peer-deps --no-audit --no-fund
```

Verify: `node -e "import('/home/eckelon/gentle/agent/npm/node_modules/@earendil-works/pi-ai/dist/api/openai-completions.lazy.js').then(m=>console.log(Object.keys(m)))"`
→ `[ 'openAICompletionsApi' ]`, then `gentle-shell -p "say ok"`.

Do **not** run `pi update` / `pi install` while a gentle-shell session is open: the install
rewrites that same `node_modules` under the live process (that is what produced the 11:38 break).
