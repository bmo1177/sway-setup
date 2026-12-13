# sway_setup — Catppuccin Mocha Sway rice on NixOS

[![CI](https://github.com/bmo1177/sway-setup/actions/workflows/ci.yml/badge.svg)](https://github.com/bmo1177/sway-setup/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![NixOS](https://img.shields.io/badge/NixOS-26.05-5277C3?logo=nixos&logoColor=white)](https://nixos.org)

A daily-driver [SwayFX](https://github.com/WillPower3309/swayfx) desktop for
NixOS: islands-style Waybar, wallpaper-driven theming with
[matugen](https://github.com/InioX/matugen), 12 workspaces, a 50-wallpaper
collection (not vendored — see [Install](#install)), Flatpak creative apps, and
a full terminal recording setup for tech content. It runs alongside GNOME on
the author's machine; pick **Sway** at the login screen.

## Contents

- [Screenshots](#screenshots)
- [Requirements](#requirements)
- [Install](#install)
- [What's inside](#whats-inside)
- [Features](#features)
- [Keybindings](#keybindings)
- [Customization](#customization)
- [Repo layout](#repo-layout)
- [Development & checks](#development--checks)
- [Troubleshooting](#troubleshooting)
- [Uninstall / restore](#uninstall--restore)
- [Credits & license](#credits--license)

## Screenshots

| | | |
|---|---|---|
| ![Desktop](screenshots/desktop.png)<br>**Desktop** — islands bar, `us` layout flag, race wallpaper | ![Tiled session](screenshots/work.png)<br>**Tiled session** — fastfetch + yazi wallpaper library | ![App launcher](screenshots/launcher.png)<br>**Launcher** — fuzzel drun (`Super+D`) |
| ![Window switcher](screenshots/switcher.png)<br>**Switcher** — swayr across workspaces (`Alt+Tab`) | ![Power menu](screenshots/powermenu.png)<br>**Power menu** — wlogout (`Super+Shift+E`) | ![Wallpaper picker](screenshots/wallpaper.png)<br>**Wallpaper picker** — auto-theme (`Super+W`) |

<p align="center">
  <img src="screenshots/cheatsheet.png" alt="Cheatsheet — every shortcut (Super+/)" width="860"><br>
  <b>Cheatsheet</b> — every shortcut, auto-generated from the Sway config (`Super+/`)
</p>

## Requirements

- **NixOS 26.05** (the flake pins `nixos-26.05`; other versions may work but
  are untested)
- Either flakes enabled, or a traditional `/etc/nixos/configuration.nix`
  (see the three install options below)
- `git` and `bash` to clone and run the installer

> **Note:** this is a personal rice, tuned for the author's 14" 1080p laptop
> at 1.25× scale (via kanshi). Everything is parameterized or easy to tweak —
> see [Customization](#customization).

## Install

Two halves: the **NixOS module** installs system packages, and
**`install.sh`** installs the dotfiles into `~/.config`. Both are safe to
re-run.

### 1. System packages — pick one option

**Option A — flake module (recommended):**

```nix
# flake.nix
{
  inputs.sway_setup.url = "github:bmo1177/sway-setup";

  outputs = { nixpkgs, sway_setup, ... }: {
    nixosConfigurations.<host> = nixpkgs.lib.nixosSystem {
      modules = [
        sway_setup.nixosModules.default
        ./configuration.nix # where you set swaySetup.* options, if needed
      ];
    };
  };
}
```

**Option B — import the module directly (no flakes):**

```nix
# /etc/nixos/configuration.nix
imports = [ /path/to/sway_setup/nixos/sway.nix ];
```

**Option C — minimal snippet:** paste `nixos/sway-binnewbs-snippet.nix` into
`programs.sway.extraPackages` in `/etc/nixos/configuration.nix`. This skips
the declarative wiring (portals, fonts, tmux, bash init) that the full module
provides, so prefer A or B.

Then rebuild:

```bash
sudo nixos-rebuild switch
```

### 2. Dotfiles

```bash
git clone https://github.com/bmo1177/sway-setup.git
cd sway_setup
./install.sh           # copy mode (default)
# ./install.sh --link  # live-symlink ~/.config/<dir> -> repo/config/<dir>
```

`./install.sh`:

- backs up every `~/.config` piece it touches to a timestamped
  `~/.config-backup-<timestamp>/` (restore instructions below),
- installs everything from `config/` — or symlinks it in `--link` mode, so
  edits in the repo apply immediately on Sway reload,
- preserves your live matugen theme files, `current_wallpaper` symlink, and
  the tmux Catppuccin plugin across copy-mode reinstalls,
- links `sway-inhibit-toggle` to `~/.local/bin` and repairs the Waybar
  `config` / `style.css` symlinks,
- creates `~/Pictures/wallpapers`, `~/Pictures/Screenshots`, and
  `~/Videos/screencasts`,
- runs `sway-doctor` to validate configs and runtime binaries, then prints
  any remaining manual steps.

> **Warning:** do **not** `cp -r config/* ~/.config/` by hand — the installer
> handles backups, symlink repair, and theme preservation for you.

### 3. First login

1. Log out → pick **Sway** at the login screen → log back in.
2. Drop images into `~/Pictures/wallpapers/`, then press **`Super+W`** to
   pick one — colors are extracted and applied everywhere (see
   [Features](#features)). Startup uses the fast `sway-wallpaper --restore`
   path unless colors haven't been generated yet.
3. Press **`Super+/`** any time to see every shortcut.

### 4. Flatpaks (optional)

The module enables Flatpak. Add Flathub and install the creative apps
(OBS Studio, Kdenlive, FilmCraft, PhotoCraft, PdfCraft) from each app's
GitHub releases:

```bash
flatpak remote-add --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
```

### Rebuild notes

- `swww` was renamed to `awww` in nixpkgs; Kdenlive lives at
  `kdePackages.kdenlive`.
- `matugen 4.0.0` needs `--source-color-index 0` for non-interactive image
  palettes (with an `ffmpeg` vibrant-average fallback in
  `config/sway/scripts/sway-wallpaper`).

## What's inside

| Area | Details |
|---|---|
| Compositor | SwayFX 0.5.3 (blur, shadows, rounded corners), 14" 1080p @ 1.25 scale via kanshi |
| Theme | Catppuccin Mocha / Material You UI; `Super+W` extracts wallpaper colors via `matugen image --source-color-index 0`, and `Super+Ctrl+W` flips between Matugen dynamic and pure Catppuccin Mocha across bar, launcher, Sway borders, GTK 3/4, lock screen and fzf (foot and starship stay fixed) |
| Terminal / shell | foot — Adwaita Dark, fixed (JetBrainsMono Nerd Font 11) · tmux (Catppuccin full bar: session/dir left; git, uptime, RAM, CPU, clock right; `Ctrl-s` prefix, `h/j/k/l`, rounded pills, session restore, which-key menu) · fixed starship prompt + fzf · zoxide, eza, bat, fd, fastfetch |
| Bar | Waybar islands (switchable styles: `islands`, `minimal-pills`, `full-bar`; layouts: `bintang-default`, `compact`): 6 quick launchers, numbered workspaces 1–12, layout flag (`us`/`ara`, click to switch), live recording timer, swaync indicator, battery, idle-inhibit toggle, system drawer (cpu/mem/temp), network, audio drawer, power |
| Notifications | swaync (themed, canonical, blurred layer) · mako config kept as unused fallback · power menu: wlogout (themed) |
| Launcher | fuzzel (drun, clipboard history, wallpaper picker, cheatsheet) |
| Extras | Alt+Tab + Super+Tab window switchers (swayr), workspace overview (`Super+Shift+Tab` via `sov`), interactive resize mode (`Super+Alt+R`), dropdown scratchpad (``Super+` ``), focus mode, keystroke overlay (wshowkeys), night light (gammastep), smart lid-close lock, smart gaps |
| Apps | OBS Studio, Kdenlive, FilmCraft, PhotoCraft, PdfCraft (Flatpaks), Obsidian, Warp, VS Code |
| Recording | OBS (RNNoise mic filter built in, wlr portal for Wayland capture), `Super+Shift+R/N` region clips (live Waybar timer), `--system` desktop-audio mode, toggleable GIFs (`Super+Shift+G`), window/OCR screenshots, swappy annotate, color picker |

**Window placement:** there are no `assign` rules — Firefox, Brave, and
Chrome all open on whichever workspace you are on, so links stay put.

## Features

- **Wallpaper-driven theming** — `Super+W` opens a floating yazi picker;
  matugen regenerates colors for Waybar, fuzzel, Sway borders, GTK 3/4,
  swaync, wlogout, the lock screen, tmux, starship, and fzf. `Super+Ctrl+W`
  flips cleanly between **Wallpaper Dynamic (matugen)** and fixed
  **Catppuccin Mocha**; foot and starship stay fixed either way.
- **Waybar presets** — `Super+Ctrl+B` cycles bar styles (`islands`,
  `minimal-pills`, `full-bar`), `Super+Alt+B` switches layouts
  (`bintang-default` ↔ `compact`), `Super+Ctrl+H` hides/shows the bar, and
  `Super+R` restarts it.
- **Dropdown scratchpad** (``Super+` ``) — spawns or toggles a centered
  floating `foot` terminal (`drop-term`) on any workspace without losing
  your shell state.
- **Interactive resize mode** (`Super+Alt+R`) — enters Sway resize mode
  (`sway/mode` badge appears on Waybar); resize with `h/j/k/l` or arrow keys
  (`10px`, hold `Shift` for `50px`), exit with `Esc` or `Enter`.
  (`Super+Ctrl+Arrows` still resizes `50px` directly.)
- **Workspaces & monitors** — `Super+Shift+Tab` toggles the `sov` live
  thumbnail overview, `Super+Shift+[ / ]` carries a window to the
  adjacent workspace and follows it, and
  `Super+Ctrl+Shift+Left/Right` throws the current workspace onto an
  external display. `Super+Shift+P` opens the display switcher: laptop-only,
  extend left/right, clamshell, scaling (`1.0×`/`1.25×`/`1.5×`), kanshi
  reload, or `nwg-displays` — all from fuzzel.
- **Smart locking & lid handling** — `Super+L` and lid-close/suspend lock
  immediately with zero grace period (no accidental trackpad-wake unlocks)
  and show your active layout (`us`/`ara`). Idle timeouts keep a 2-second
  grace window, lid-close skips locking when docked, and opening the lid
  wakes `eDP-1`.
- **Recording & screenshots** —
  - `Super+Shift+R` / `Super+Shift+N`: region recording with a live `MM:SS`
    pill in Waybar; waits for `wf-recorder` to finalize the `.mp4` before
    notifying. `sway-record --system` (or middle-clicking the recording pill)
    captures desktop audio.
  - `Super+Shift+G`: animated GIF — press again mid-recording to stop early
    and render immediately.
  - `Super+Alt+Print`: focused-window screenshot, copied to clipboard.
    `Super+Shift+O`: region OCR via `tesseract` straight into the clipboard.
    Cancelling `slurp` never fails `grim`, and `Super+Ctrl+V` (cliphist)
    includes a `[Clear clipboard history]` entry.
- **Health checks** — `sway-doctor` validates symlinks, `sway -C`, JSON
  configs, `fuzzel --check-config`, `input` group membership, and missing
  runtime binaries. Run it as `~/.config/sway/scripts/sway-doctor`, or with
  `--repo` inside a checkout to lint before deploying. `./install.sh` runs
  it automatically.
- **Auto-synced cheatsheet** — `Super+/` parses the `#@` shortcut tags
  directly from `config/sway/config`, so the help overlay can never drift
  from the real bindings.

## Keybindings

`Super` = Windows key. Highlights only — press `Super+/` for the full,
auto-generated list.

| Keys | Action |
|---|---|
| Super+Return / D / E / B / C / N | Terminal / launcher / Files / browser / Code / Obsidian |
| ``Super+` `` | Dropdown scratchpad terminal |
| Super+Q, Super+F, Super+Shift+F | Close / fullscreen / focus mode (fullscreen + hide bar) |
| Super+Alt+R | Interactive resize mode (arrows/HJKL, Shift for 50px) |
| Super+1..0, Super+F11/F12 | Workspaces 1–12 (Shift moves windows; `Super+Shift+[` / `]` follows) |
| Super+Ctrl+Shift+Left/Right | Move current workspace to external monitor |
| Alt+Tab, Super+Tab, Super+Shift+Tab | Window switcher / all-workspace switcher / `sov` overview |
| Super+W | Wallpaper picker (floating yazi) + auto-theme |
| Super+Shift+E / Super+L | Power menu / immediate lock |
| Super+Shift+X | Screen off/on toggle |
| Super+I | Keystroke overlay (recordings) |
| Super+O | Idle-inhibit toggle (`sway-inhibit-toggle`, symlinked at `~/.local/bin/`) |
| Super+Minus / Super+Shift+Minus | Scratchpad show / send to scratchpad |
| Print / Super+Print / Super+Shift+S | Screenshots (region/full/annotate) |
| Ctrl+Print / Super+Alt+Print / Super+Shift+O | Region to clipboard / active window / OCR text (`tesseract`) |
| Super+Shift+R | Region screen recording (toggle to stop, live bar timer, `~/Videos/screencasts/`) |
| Super+Shift+N | Region recording with mic (`~/Videos/screencasts/`) |
| Super+Shift+G | Instant animated GIF (press again to stop early, `~/Pictures/Screenshots/`) |
| Super+Shift+W / Super+Ctrl+W | Wallpaper picker (fuzzel list) / theme preset (Matugen vs Catppuccin Mocha) |
| Super+Shift+P | Display layout, scale & `kanshi` switcher |
| Super+Ctrl+C | Color picker (copies hex) |
| Super+Ctrl+V | Clipboard history |
| Super+Ctrl+T / Super+Ctrl+H / Super+R / Super+Shift+C | Night light / hide-show bar / restart bar / reload Sway config |

## Customization

### NixOS module options (`swaySetup.*`)

All options default to the daily-driver setup, so a bare import works
unchanged. Override only what you need:

```nix
swaySetup = {
  user = "alice";               # primary user (input group for wshowkeys); null to skip
  includeCreatorApps = false;   # nautilus, obs-studio, kdenlive, celluloid, file-roller
  includeShellTweaks = false;   # eza, bat, zoxide, starship, fd, fastfetch, jq
  includeTmux = false;          # Catppuccin tmux + continuum/resurrect + which-key
};
```

| Option | Type | Default | Description |
|---|---|---|---|
| `swaySetup.enable` | bool | `true` | Enable the whole setup |
| `swaySetup.user` | null or string | `"devlab"` | User added to the `input` group (for wshowkeys); `null` to skip |
| `swaySetup.includeCreatorApps` | bool | `true` | Creative/utility desktop apps |
| `swaySetup.includeShellTweaks` | bool | `true` | Modern CLI tools and bash init |
| `swaySetup.includeTmux` | bool | `true` | Catppuccin Mocha tmux configuration |

### Runtime switches (no rebuild needed)

- **Bar style/layout:** `Super+Ctrl+B` / `Super+Alt+B`
- **Theme preset:** `Super+Ctrl+W` (Matugen ↔ Catppuccin Mocha)
- **Displays/scale:** `Super+Shift+P`
- **Dotfiles:** edit `~/.config/...` directly in copy mode, or use
  `./install.sh --link` to edit the repo live (note: in `--link` mode,
  `Super+W` matugen writes update the tracked theme files in the repo).

## Repo layout

```
config/        # dotfiles mirrored to ~/.config/ (sway, waybar, foot, fuzzel,
               #   swaync, wlogout, swayr, matugen, gtk-3.0, gtk-4.0, tmux,
               #   starship, fzf, mako, kanshi, gammastep, fontconfig)
               # Waybar: config -> configs/bintang-default (+ compact),
               #         style.css -> styles/islands.css (+ minimal-pills, full-bar).
               # Switch with Super+Ctrl+B (style) / Super+Alt+B (layout).
nixos/
  sway.nix                    # parameterized importable module (swaySetup.*)
  sway-binnewbs-snippet.nix   # minimal paste-in extraPackages fragment
flake.nix      # nixosModules.default, devShells, checks.<sys>.lint
flake.lock     # pinned nixpkgs lockfile (nixos-26.05)
install.sh     # dotfile installer (--copy default / --link)
screenshots/   # README screenshots + social-preview.jpg (1280×640)
.github/       # CI: bash/shellcheck/jq lints + nix flake check
LICENSE        # MIT
```

Wallpapers live in `~/Pictures/wallpapers/` (50 and counting, not vendored
here). `~/.config/sway/current_wallpaper` is a symlink into that directory
(never committed, gitignored).

## Development & checks

```bash
nix flake check                 # lint: bash -n, shellcheck, jq, fuzzel --check-config
nix develop                     # dev shell with the rice + lint tools
./config/sway/scripts/sway-doctor --repo   # validate configs before deploying
```

CI (`.github/workflows/ci.yml`) runs the same bash/shellcheck/jq lints and
`nix flake check` on every push to `main` and every pull request.

> **Tip:** run `nix flake check` after `git add` — it lints the scripts,
> JSONs, and `fuzzel.ini` exactly as CI will.

## Troubleshooting

- **`sway-doctor` first** — `~/.config/sway/scripts/sway-doctor` (or
  `--repo` in this directory) runs all config, symlink, JSON, `fuzzel`,
  `sway -C`, and runtime-binary checks.
- `sway -C -c ~/.config/sway/config` validates the Sway config.
- `python3 -m json.tool ~/.config/waybar/config` validates the Waybar JSON.
- Missing-binary warnings from `./install.sh` → rebuild with `nixos/sway.nix`.
- Double Waybar after reload → `Super+R` (`waybar-restart` kills
  `-wrapped` binaries correctly).
- `swaync.service` user unit is intentionally masked: Sway itself autostarts
  `swaync -s ~/.config/swaync/style.css`, so the systemd duplicate only
  restart-looped (`start-limit-hit`). Unmask it if you ever drop the `exec` line.
- `swayrd` socket stale → Alt+Tab/Super+Tab self-heal and restart the daemon.
- No wallpaper at login → drop images in `~/Pictures/wallpapers`, press `Super+W`.

## Uninstall / restore

Each `./install.sh` run backs up what it overwrites to a timestamped
`~/.config-backup-<timestamp>/`. To restore one piece:

```bash
cp -a ~/.config-backup-<timestamp>/<name> ~/.config/<name>
```

To remove the setup entirely: restore the backup(s), remove the
`swaySetup` import (or set `swaySetup.enable = false;`) from your NixOS
configuration, then `sudo nixos-rebuild switch`.

## Credits & license

Binnewbs/arch-hyprland and JaKooLit for the rice ideas; Catppuccin, SwayFX,
Waybar, swaync, wlogout, fuzzel, matugen, awww, swayr, ArtCraft crew.

MIT — see [LICENSE](LICENSE).
