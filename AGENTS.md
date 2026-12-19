# Managing Dotfiles with chezmoi

This repository manages dotfiles with [chezmoi](https://chezmoi.io). chezmoi
keeps a *source* tree under `home/` and renders it into `$HOME`, writing real
files (not symlinks) — so it works even with apps that rewrite their own config
file in place. Apps that keep their settings in `UserDefaults` instead of a config
file are handled by the capture + `defaults import` mechanism
described below.

## Requirements

- **Nerd Font** (e.g. JetBrainsMono Nerd Font) — the zsh prompt uses Nerd Font
  icons (``, ``). Without a Nerd Font these will render as boxes.

## Workflow — never the other way round

Two rules, and they are not the same thing:

1. **The repo records the real config.** If the live state has settings the repo lacks — a
   hotkey set in an app's GUI, a pref an app upgrade added — run the matching
   `scripts/capture-*-settings.sh` so the repo reflects reality. Never write off a live
   setting as "drift" just because the repo does not have it yet.
2. **Every change goes into the source tree first, then `chezmoi apply`.** Never edit a file
   in `$HOME`, and never `defaults write` a managed domain by hand. Edit `home/...`, apply,
   verify. Back-filling the repo after poking `$HOME` is not the workflow.

## Source layout

`.chezmoiroot` points chezmoi at the `home/` subdirectory, so the repo root can
also hold non-deployed files (`brew/`, docs, `zsh_benchmark.sh`).

chezmoi maps source names to target paths via attribute prefixes:

- `dot_zshrc` → `~/.zshrc`
- `dot_config/ghostty/config` → `~/.config/ghostty/config`
- `Library/Application Support/k9s/...` → `~/Library/Application Support/k9s/...`
- files ending in `.tmpl` are rendered as Go templates (e.g. `dot_config/git/config.tmpl`)

## Where chezmoi reads from

This clone is the source dir: `~/.config/chezmoi/chezmoi.toml` sets
`sourceDir = "/home/eckelon/dotfiles"` (top-level key, not under `[chezmoi]`).
Without it chezmoi uses its default `~/.local/share/chezmoi`, which on this box
was a second clone of the same repo and silently drifted from what was edited
here. If you re-run `chezmoi init`, put that line back.

## Per-machine config (work vs personal)

`home/.chezmoi.toml.tmpl` prompts once per machine ("Is this a work machine")
and stores the answer as `is_work` in the local chezmoi config
(`~/.config/chezmoi/chezmoi.toml`, **not** in this repo). Templates branch on
it — e.g. `home/dot_config/git/config.tmpl` only pulls in the private git
identity (`~/.git-private-config/config`) on work machines.

To add a per-machine difference: rename the file to `*.tmpl` and use
`{{ if .is_work }}…{{ else }}…{{ end }}`.

Two things are guarded this way and must stay that way:

- **`dot_claude/` → `~/.claude` is work-machine only**: `.chezmoiignore` excludes
  `.claude` on personal machines, and the `.claude/skills` external only pulls
  where `is_work` is true.
- **The personal git email is not in this repo**: `home/.chezmoi.toml.tmpl`
  prompts for it on personal machines and stores it in the local, unversioned
  `~/.config/chezmoi/chezmoi.toml` (`git_personal_email`); the work email uses
  the same mechanism (`git_email`).

## External repositories

`home/.chezmoiexternal.toml` declares upstream repos that chezmoi clones into
`$HOME` at apply time (these replaced the old git submodules):

- zsh plugins: `zsh-autosuggestions`, `zsh-completions`,
  `zsh-history-substring-search`, `pure`, `fast-syntax-highlighting`
- private: `zsh-private-config` and `claude-skills` (SSH URLs — the content
  stays in those private repos; only the URL is public here)

They refresh on `chezmoi apply` per their `refreshPeriod` (168h).

## herdr local plugins

`home/dot_config/herdr/local-plugins/` contains local herdr plugins deployed by
chezmoi to `~/.config/herdr/local-plugins/`. The run_onchange script
`run_onchange_after_link-herdr-plugins.sh.tmpl` links them into herdr
automatically on `chezmoi apply`.

| Plugin | Keybinding | What it does |
| --- | --- | --- |
| `lazygit` | `prefix+y` | Toggle lazygit in a right split pane |
| `nvim` | `prefix+.` | Toggle nvim (opens `.` in repo dir) in a right split pane |

Keybindings are in `home/dot_config/herdr/config.toml`.

## Scripts

`home/run_onchange_after_compile-zsh.sh.tmpl` precompiles the zsh files to
`.zwc` bytecode for faster shell startup. It is keyed to the hash of the zsh
sources, so it only reruns when they change.

## OmniWM (window manager + launcher)

OmniWM is the window manager and launcher: tiling, workspaces and a command
palette. Its only managed file is `settings.luau`, a Luau text file deployed by
`chezmoi apply`.

Unlike the old `defaults`-based apps there is no capture script: when the app's
Settings UI rewrites the file, version the change with `chezmoi re-add`.
`~/.config/omniwm/shell/` and `omniwm-config.d.luau` are app-generated and
ignored (`home/.chezmoiignore`).

OmniWM supersedes both Tinycast (window management + launcher) and Superkey
(hyper key — OmniWM has a built-in Caps Lock / Right Command "System Hyper
Trigger"). It must not run alongside another resident window manager.

It lives in `/Applications/OmniWM.app`, installed via
`brew install --cask omniwm`.

## Turbo (launcher + window manager)

Turbo ([jamieweavis/turbo](https://github.com/jamieweavis/turbo), MIT, v0.1.9)
provides the palette (`⌘Space`), clipboard history (`⌘⇧C`) and window snapping.
Its only managed file is `home/dot_config/turbo/config.toml`, a plain TOML file
deployed by `chezmoi apply` to `~/.config/turbo/config.toml`.
Turbo's Settings window writes back to that same file, so GUI changes must be
versioned with `chezmoi re-add`; it is symlink-friendly, since its writes replace
the target and leave the link intact. The hotkeys replicate the old Tinycast
settings. No custom shell commands were migrated. The captured config enables
file search (`launcher.files`) and window drag (`window_drag`) next to the
palette, clipboard and snapping hotkeys.

Turbo's own hyper key is off (`[hyper_key] enabled = false`, so no hidutil
Right Command → F18 remap and no event tap). Superkey produces the ⌃⌥⇧⌘ chord and
Turbo's seven Hyper+key window hotkeys are Carbon shortcuts that consume it.
Tinycast hotkeys with no Turbo equivalent are make-larger, make-smaller and
switch-windows; `Maximize` on Hyper+F approximates Tinycast's toggle-fullscreen.

Turbo has no official Homebrew cask. `brew/Casks/turbo.rb` is a local cask, and
it installs because `/opt/homebrew/Library/Taps/eckelon/homebrew-dotfiles` is a
symlink to `/Users/eckelon/dotfiles/brew`, so the tap must be trusted:

```bash
brew trust eckelon/dotfiles   # writes ${XDG_CONFIG_HOME}/homebrew/trust.json when XDG_CONFIG_HOME is set
brew install --cask eckelon/dotfiles/turbo
```

Homebrew 7 rejects `brew install --cask ./path/to/cask.rb`; the tap form above is
the only supported one. The cask requires macOS 26+ and Apple Silicon (`depends_on
arch: :arm64`), and Turbo needs Accessibility permission for hotkeys and window
management. `home/.chezmoiignore` skips `.config/turbo` on non-darwin machines.

Turbo and OmniWM must not run together — one resident window manager only.

## Superkey (Caps Lock layer)

Superkey (brew cask `superkey`, licensed) is used for one thing only: Caps Lock
releases as Escape, and held Caps Lock with `h`/`j`/`k`/`l` sends the arrow keys.
Everything else it can do (Seek, wasd arrows, delete-forward) is off. Its
preferences are applied by `home/run_onchange_after_apply-superkey-settings.sh.tmpl`
with `defaults write com.knollsoft.Superkey`; the disables are written explicitly
because leftover plist values win over a missing key. The Paddle license keys in
that domain must never be touched. Superkey is the only key remapper:
`keyRemap=1`, `physicalKeycode=231` (Right Command), `hyperFlags=1966080`
(⌃⌥⇧⌘), plus Caps Lock tap → Escape and held hjkl → arrows. Those `defaults`
writes only record the state: the run_onchange script clicks the "Remap key to
hyper key" checkbox through AppleScript so Superkey's own engine installs the
Right Command → F18 mapping; the same AppleScript enables Superkey's own
"Remap caps lock to: F18" preset, so the Caps layer is app-native instead of only
an external hidutil mapping. Caps Lock is HID-remapped to F18 as well, so it can
never latch below the tap; the LaunchAgent `com.user.superkey-hyper-remap`
runs at login and whenever `WatchPaths` sees Turbo's clipboard WAL change
(which happens when Turbo launches), waits 3 seconds before checking so Turbo's
launch-time strip has already happened, restoring both F18 mappings only if
missing; no polling process.

## Homelab profile (Linux/Ubuntu)

Two Linux profiles coexist in this repo — the Arch personal laptop and the Ubuntu
homelab. The agent usually runs on the Arch laptop; **always check
`/etc/os-release` on the current machine before choosing pacman vs apt** — never
assume the homelab from this section alone.

`chezmoi init --apply eckelon` on an Ubuntu machine prompts `is_homelab = true`.
The run_onchange script `run_onchange_after_install-linux-packages.sh.tmpl`
runs on every Linux machine: on Arch (personal laptop) it installs the CLI
toolset from the official repos with pacman (eza, lazygit, bat, fd, ripgrep,
fzf, zoxide, git-delta, neovim); on the Ubuntu homelab it apt-installs the same
plus GitHub builds where apt ships stale versions (nvim, fzf, lazygit). On both
it also installs herdr and pi, and sets zsh as the default shell. macOS-only
configs (Ghostty, `~/Library`, `~/.brew`) are excluded via `.chezmoiignore` —
they never deploy to Linux. The root-level `brew/` directory (Brewfile tooling) is also
macOS-only and lives outside the `home/` source tree, so chezmoi never deploys it.

Shared across platforms: zsh config, git config, lazygit config, herdr config +
local plugins, nvim config. The keyboard is `us`/`altgr-intl` plus a keyd layout
(`dot_config/keyd/default.conf`; the package script installs and enables keyd,
`run_onchange_after_keyd-layout.sh` pushes the layout to root-owned `/etc/keyd`)
-- read that file's header before changing any of it. `dot_config/hypr/clipkeys.py`
runs under Hyprland (`exec-once`) and re-binds Super+C/V through keyd's socket on
every focus change, so terminals get Ctrl+Shift+C/V; keyd restarts drop those
bindings and the script re-applies them within a minute. Linux-only desktop configs
(Hyprland, waybar,
nwg-dock-hyprland) deploy on Linux machines and are excluded on macOS via
`.chezmoiignore`. The pinned-apps list of the dock lives in `~/.cache`
(`nwg-dock-pinned`) and is runtime state, not versioned — manage it by
right-clicking apps in the dock.

## Private content

Anything private lives in a separate private repo referenced as an external, or
behind the `is_work` template guard — it never enters this public repo. For true
secrets, chezmoi templates can also pull from a password manager at apply time.

## Commit policy

Never create docs-only or chore-only commits — no matter how small. Every
change (including README/AGENTS.md edits and formatting autofixes) is folded
into the main session commit with `git commit --amend`. One body of work =
one commit.

Commit title: the main purpose of the change, as the user frames it (e.g.
"lighten nvim config"); everything else goes in the body. Never mention
sessions, agents, AI, dates or meta-work in commit messages.

**Never rewrite history.** No `rebase`, no `reset --hard` onto upstream, no
force-push, no amending anything already pushed. Divergence is solved with a
`git merge` and explicit conflict resolution, so every commit keeps the hash
and the shape it was authored with.

## Common commands

- Bootstrap a new machine: `chezmoi init --apply eckelon`
- Apply pending changes: `chezmoi apply`
- Preview changes: `chezmoi diff`
- Edit a managed file: `chezmoi edit ~/.zshrc`
- Capture a change made directly in `$HOME` (e.g. an app rewrote its config):
  `chezmoi re-add` (or `chezmoi add ~/path` for a new file)
- Pull upstream + apply: `chezmoi update`

## Homebrew Package Management (`brew/`)

The `brew/` directory manages Homebrew packages declaratively using a Brewfile.
It is independent of chezmoi (it is not part of the `home/` source tree). It
contains three files:

- **`brew/Brewfile`**: Declares all top-level Homebrew formulae, casks, and uv tools. Dependencies are intentionally excluded — they are installed automatically when their parent packages are installed.
- **`brew/restore-brewfile.sh`**: Restores all packages from the Brewfile. Installs Homebrew first if not present. Use on a fresh machine: `./brew/restore-brewfile.sh`
- **`brew/update-brewfile.sh`**: Regenerates the Brewfile from the current system state. It runs `brew autoremove` to clean orphaned dependencies, then `brew bundle dump` to capture all packages, and finally filters the output using `brew leaves` to keep only top-level formulae (not dependencies).

### Key Decisions

- The Brewfile only contains **top-level packages**, not dependencies. When a package like `helmfile` is removed and its dependency `helm` should remain, `helm` must be explicitly installed (`brew install helm`) so it becomes a top-level package.
- Packages that were once explicitly installed but are actually libraries (e.g., `gdbm`, `libffi`) should be uninstalled to keep the Brewfile clean. `brew autoremove` alone won't remove them if they're marked as "installed on request".
- The `update-brewfile.sh` script should be run after any `brew install` or `brew uninstall` to keep the Brewfile in sync.
- The Brewfile declares `cask "superkey"` and the local-tap `cask "eckelon/dotfiles/turbo"`; `omniwm` is no longer listed.
- The Brewfile is one shared, machine-local snapshot: regenerating it on the work laptop overwrites what the personal machine recorded.

## Eclipse

The install is `~/eclipse/java-2026-09/Eclipse.app` (not `/Applications`, that path is stale).
Its `eclipse.ini` is tracked in `home/eclipse/...`, so the install-level settings survive a
chezmoi apply. **Caveat:** the app bundle name carries the release (`java-2026-09`); installing
a newer release lands in a new directory and the tracked ini does not apply there automatically.
No dropin bundle is installed: fonts and the Package Explorer behave as Eclipse ships them.

- **The sponsor popup at startup** has two independent sources, both now switched off in the
tracked `eclipse.ini`:
  - `-Dorg.eclipse.oomph.setup.donate=false` — the donate command (`DonateHandler`), which
    opened both an internal browser tab and the external donate page.
  - `-Dorg.eclipse.oomph.setup.notification=false` — the branding *notification* annotation
    (`https://www.eclipse.org/sponsor/ide/?scope=...`, label `SPONSOR`), opened by
    `NotificationViewPart` in an internal tab. Nothing to do with the donate flag.
  `~/.eclipse/org.eclipse.oomph.setup/setups/brandingNotificationURIs.txt` and
  `notificationURIs.txt` are the "already shown" memory of those two paths. They used to be
  tracked as empty 0444 files, which never stopped the popup (an empty list means "nothing shown
  yet"); nothing in this repo tracks them now and Oomph no longer reads or writes them because
  both properties above short-circuit that code. If the popup ever comes back, check the two
  `-D` flags first.
- **Heap** is pinned in the same `eclipse.ini`: `-Xms1g -Xmx4g` (16 GB machine — the JVM's own
  ceiling was already 4 GB, the gain is committing 1 GB instead of starting at 8 MB).
- **The dark theme is not an Eclipse setting**: Eclipse's packaged themes are only `Dark`
  and `Light`, and on macOS it follows the system dark mode. The old "Classic" 3.x theme was
  removed from the platform (commit `8059976`). The setup used the community **Planet Themes**
  plugin (PyvesB, update site
  `https://raw.githubusercontent.com/PyvesB/eclipse-planet-themes/updatesite`, theme `Moon`),
  which has to be installed by hand and is not installed in `java-2026-09` — requesting that
  theme id anywhere only logs "theme not found; falling back to default theme".

What still has to be set **inside each workspace** cannot be tracked as a dotfile: run
`scripts/eclipse-workspace-settings.sh` (no arguments covers `~/Developer/2dgame` and
`~/eclipse-workspace`, or pass workspace paths). It sets the `Moon` theme id — which needs
Planet Themes installed, else it falls back with a warning — and keeps Oomph out of the
startup list. **Close Eclipse first**: it rewrites its own preferences on exit.

Package Explorer nesting (`Package Presentation → Hierarchical`) has no preference behind
it — it is view state (`layout=1` in the view's memento), so it is per-workspace and must be
toggled once in the UI. Nothing to version.
