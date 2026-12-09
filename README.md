# Yet Another Dotfiles Repo

Managed with [chezmoi](https://chezmoi.io).

Want to try them?

1. Install chezmoi (in mac `brew install chezmoi`)
2. `chezmoi init --apply eckelon`

`chezmoi init` clones this repo, asks whether the machine is a work machine,
pulls in the external repos (zsh plugins, Pure, fast-syntax-highlighting, and
the private configs), and writes everything into `$HOME`.
Re-run `chezmoi apply` after pulling changes, or `chezmoi update` to pull and
apply in one step.

## Homebrew Package Management

The `brew/` directory manages Homebrew packages declaratively (**macOS only** —
it is not part of the `home/` source tree and is never deployed to Linux):

- **`brew/Brewfile`** — Lists all top-level formulae, casks, and uv tools (dependencies are excluded since they get installed automatically).
- **`brew/restore-brewfile.sh`** — Installs Homebrew if missing, then installs all packages from the Brewfile. Run this on a fresh machine.
- **`brew/update-brewfile.sh`** — Regenerates the Brewfile from currently installed packages, filtering out dependencies to keep only top-level ones.

```sh
# Restore packages on a new machine
./brew/restore-brewfile.sh

# Update the Brewfile after installing/removing packages
./brew/update-brewfile.sh
```

## gentle-shell

The binary is not tracked here (it is an npm global):

```sh
npm i -g gentle-pi      # macOS and Linux, brings its own pinned Gentle AI
```

npm 11 skips install scripts by default; that postinstall is what downloads the
Gentle AI binary. On an upgrade, allow it explicitly:

```sh
npm i -g --allow-scripts=gentle-pi,protobufjs gentle-pi
```

What this repo does track is the wiring around it: `~/.local/bin/pi-gentle` (the
launcher that starts it in `$HOME`) and the `GENTLE_PI_*` exports in `.zshrc`.

Launch it as `pi-gentle` (or `gentle-shell --link`). The out-of-the-box home is
isolated: it starts with an empty `auth.json`, no `models.json` and therefore no
model to pick, so it answers "No models available". Make the shared home the
default once per machine, then plain `gentle-shell` works too:

```sh
gentle-shell home link      # persists {"home": "link"} in ~/.gentle-shell/config.json
```

`gentle-shell home import-pi` is the alternative (it copies `auth.json`, not your
`models.json`), which is why `--link` is the one wired here.

## OmniWM

OmniWM is the window manager and launcher: tiling, workspaces and a command
palette. Its only managed file is `settings.luau`, a Luau text file deployed by
`chezmoi apply`.

Unlike the old `defaults`-based apps there is no capture script: when the app's
Settings UI rewrites the file, version the change with `chezmoi re-add`.
`~/.config/omniwm/shell/` and `omniwm-config.d.luau` are app-generated and
ignored.
