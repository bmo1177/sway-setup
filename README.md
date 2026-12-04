# sway_setup — Catppuccin Mocha Sway rice on NixOS

My daily-driver Sway setup: SwayFX + islands-style Waybar, wallpaper-driven
theming (matugen), 12 workspaces, 50-wallpaper collection, Flatpak creative apps,
and a full recording setup for tech content. Built on NixOS 26.05 alongside GNOME.

## Screenshots

| | | |
|---|---|---|
| ![Desktop](screenshots/desktop.png)<br>**Desktop** — islands bar, `us` layout flag, race wallpaper | ![Tiled session](screenshots/work.png)<br>**Tiled session** — fastfetch + yazi wallpaper library | ![App launcher](screenshots/launcher.png)<br>**Launcher** — fuzzel drun (`Super+D`) |
| ![Window switcher](screenshots/switcher.png)<br>**Switcher** — swayr across workspaces (`Alt+Tab`) | ![Power menu](screenshots/powermenu.png)<br>**Power menu** — wlogout (`Super+Shift+E`) | ![Wallpaper picker](screenshots/wallpaper.png)<br>**Wallpaper picker** — auto-theme (`Super+W`) |
| | ![Cheatsheet](screenshots/cheatsheet.png)<br>**Cheatsheet** — every shortcut (`Super+/`) | |

## Quick reinstall

```bash
git clone https://github.com/bmo1177/sway_setup.git
cd sway_setup
./install.sh
```

The script backs up your current `~/.config` pieces (timestamped), installs
everything from `config/` (pass `--link` to symlink instead of copying),
links `sway-inhibit-toggle` to `~/.local/bin`, repairs the Waybar
`config`/`style.css` symlinks, creates `~/Pictures/wallpapers` +
`~/Pictures/Screenshots`, runs `sway-doctor` to check configs & runtime
binaries, and prints the remaining manual steps.

Restore a backup: `cp -a ~/.config-backup-<timestamp>/<name> ~/.config/<name>`

### NixOS module — flake or copy

Flake-based NixOS configs can import the Sway setup as a module:

```nix
# flake.nix
inputs.sway-setup.url = "github:bmo1177/sway_setup";

# configuration.nix
imports = [ inputs.sway-setup.nixosModules.default ];
```

Then run `./install.sh` once for the dotfiles (or `./install.sh --link` to
live-symlink `~/.config` to the repo; backs up anything it touches).
Not on flakes? Copy `nixos/sway.nix` into your config and import it the same way.
Customize `swaySetup.user`, `swaySetup.includeCreatorApps`, etc. if not using defaults.

## What's inside

| Area | Details |
|---|---|
| Compositor | SwayFX 0.5.3 (blur, shadows, rounded corners), 14" 1080p @ 1.25 scale via kanshi |
| Theme | Catppuccin Mocha / Material You UI; `Super+W` extracts wallpaper colors via `matugen image --source-color-index 0`, and `Super+Ctrl+W` switches between Matugen dynamic and pure Catppuccin Mocha across bar, launcher, Sway borders, GTK 3/4, lock screen and fzf (foot and starship stay fixed) |
| Terminal / shell | foot — Adwaita Dark, fixed (JetBrainsMono Nerd Font 11) · tmux (Catppuccin full bar: session/dir left; git, uptime, RAM, CPU, clock right; Ctrl-s prefix, h/j/k/l, rounded pills, session restore, which-key menu) · fixed starship prompt + fzf · zoxide, eza, bat, fd, fastfetch |
| Bar | Waybar islands (switchable styles: `islands`, `minimal-pills`, `full-bar`; layouts: `bintang-default`, `compact`): 6 quick launchers, numbered workspaces 1–12, layout flag (us/ara, click to switch), live recording timer, swaync indicator, battery, idle-inhibit toggle, system drawer (cpu/mem/temp), network, audio drawer, power |
| Notifications | swaync (themed, canonical, blurred layer) · mako config kept as unused fallback · Power menu: wlogout (themed) |
| Launcher | fuzzel (drun, clipboard history, wallpaper picker, cheatsheet) |
| Extras | Alt+Tab + Super+Tab window switchers (swayr), workspace overview (`Super+Shift+Tab` via `sov`), interactive resize mode (`Super+Alt+R`), dropdown scratchpad (``Super+` ``), focus mode, keystroke overlay (wshowkeys), night light (gammastep), smart lid-close lock, smart gaps |
| Apps | OBS Studio, Kdenlive, FilmCraft, PhotoCraft, PdfCraft (Flatpaks), Obsidian, Warp, VS Code |
| Recording | OBS (RNNoise mic filter built in, wlr portal for Wayland capture), Super+Shift+R/N region clips (live Waybar timer), `--system` desktop-audio mode, toggleable GIFs (`Super+Shift+G`), window/OCR screenshots, swappy annotate, color picker |

## Repo layout

```
config/        # dotfiles mirrored to ~/.config/ (sway, waybar, foot, fuzzel,
               #   swaync, wlogout, swayr, matugen, gtk-3.0, gtk-4.0, tmux,
               #   starship, fzf, mako, kanshi, gammastep, fontconfig)
               # Waybar: config -> configs/bintang-default (+ compact),
               #         style.css -> styles/islands.css (+ minimal-pills, full-bar).
               # Switch with Super+Ctrl+B (style) / Super+Alt+B (layout).
nixos/         # sway.nix — parameterized importable NixOS module (swaySetup.*);
               # sway-binnewbs-snippet.nix — minimal paste-in fragment
flake.nix      # Flakes entry: nixosModules.default, devShells, checks.<sys>.lint
flake.lock     # Pinned nixpkgs lockfile
.github/       # CI workflow running bash/shellcheck/jq lints + nix flake check
```

Wallpapers live in `~/Pictures/wallpapers/` (50 and counting, not vendored here).
`~/.config/sway/current_wallpaper` is a symlink (never committed, gitignored).

## Install on NixOS

1. System packages — either import the module:
   ```nix
   imports = [ /path/to/sway_setup/nixos/sway.nix ];
   ```
   or paste `nixos/sway-binnewbs-snippet.nix` into
   `programs.sway.extraPackages` in `/etc/nixos/configuration.nix`, then:
   ```bash
   sudo nixos-rebuild switch
   ```
2. Install dotfiles (backs yours up first — do NOT `cp -r` by hand):
   ```bash
   ./install.sh
   ```
   Flakes users instead: add
   `inputs.sway_setup = { url = "github:bmo1177/sway_setup"; };`
   to your inputs and `imports = [ inputs.sway_setup.nixosModules.default ];`
   in `/etc/nixos/configuration.nix` (then step 1 is done declaratively;
   `swayr`, `wshowkeys`, `sov` ship in the module via `extraPackages`).
3. Log out → pick **Sway** at the login screen → log back in.
4. Flatpaks: `flatpak remote-add --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo`,
   then install the `.flatpak` bundles from each app's GitHub releases.
5. `Super+W` picks wallpaper + theme (startup uses fast `sway-wallpaper --restore`
   unless colors haven't been generated yet). `Super+/` shows every shortcut.
6. Rebuild notes: `swww` was renamed to `awww` in nixpkgs; Kdenlive lives at
   `kdePackages.kdenlive`; `matugen 4.0.0` needs `--source-color-index 0` for
   non-interactive image palettes (with `ffmpeg` vibrant-average fallback in
   `config/sway/scripts/sway-wallpaper`).

## Using the new features

- **Zero-drift dotfile linking (`./install.sh --link`)**: Symlinks `~/.config/<dir>` directly to this repo after backing up your existing configs, so tweaks apply immediately on reload. Keep the default `./install.sh` (copy mode) if you prefer keeping local `~/.config` experiments separate from git.
- **Health checks (`sway-doctor`)**: Run `~/.config/sway/scripts/sway-doctor` to check running symlinks, `sway -C`, JSON configs, `fuzzel --check-config`, `input` group membership, and missing binaries; pass `--repo` inside the git checkout to lint before deploying.
- **Dropdown scratchpad (``Super+` ``)**: Spawns or toggles a centered floating `foot` terminal (`drop-term`) across any workspace without losing your shell state.
- **Interactive resize mode (`Super+Alt+R`)**: Enters Sway resize mode (`sway/mode` badge appears on Waybar); resize smoothly with `h/j/k/l` or arrow keys (`10px`, hold `Shift` for `50px`) and exit with `Esc` or `Enter`. (`Super+Ctrl+Arrows` still resizes `50px` directly.)
- **Workspace & monitor flow (`Super+Shift+Tab`, `Super+Shift+[ / ]`, `Super+Ctrl+Shift+Left/Right`)**: Toggle the `sov` live workspace thumbnail overview, carry a window across adjacent workspaces (`Super+Shift+[ / ]`), or throw the active workspace onto an external display (`Super+Ctrl+Shift+Left/Right`).
- **Smart locking & lid handling**: `Super+L` and lid-close/suspend now lock immediately with zero grace period (preventing accidental trackpad wake unlocks) and show your active keyboard layout (`us`/`ara`). Idle timeout locks keep a 2-second grace window, lid-close skips locking when docked to an external display, and opening the lid wakes `eDP-1`.
- **Theme preset switcher (`Super+Ctrl+W`)**: Flip cleanly between **Wallpaper Dynamic (matugen)** and fixed **Catppuccin Mocha** across Sway, Waybar, SwayNC, wlogout, fuzzel, GTK 3/4, lock screen, and fzf while keeping `foot` and `starship` fixed.
- **Monitor & scale switcher (`Super+Shift+P`)**: Pick laptop-only, extend left/right, clamshell external-only, scaling (`1.0x`/`1.25x`/`1.5x`), reload `kanshi`, or open `nwg-displays` from `fuzzel`.
- **Upgraded recording & screenshots**:
  - `Super+Shift+R` / `Super+Shift+N` shows a live `MM:SS` recording pill in Waybar and waits cleanly for `wf-recorder` to finalize the `.mp4` before notifying (`sway-record --system` or middle-clicking the Waybar recording pill captures desktop audio).
  - `Super+Shift+G` captures a crisp GIF and lets you press `Super+Shift+G` again mid-recording to stop early and render immediately.
  - `Super+Alt+Print` captures + copies the focused window; `Super+Shift+O` runs region OCR via `tesseract` into your clipboard (after `nixos-rebuild`); cancelling `slurp` never fails `grim`, and `Super+Ctrl+V` (`cliphist`) includes `[Clear clipboard history]`.
- **Waybar style presets & auto-synced cheatsheet**: `Super+Ctrl+B` now includes `minimal-pills` alongside `islands` and `full-bar`, `Super+Alt+B` switches between `bintang-default` and an updated `compact` layout, and `Super+/` auto-parses `#@` shortcut tags straight from `config/sway/config`.
- **Parameterized NixOS module (`swaySetup.*`)**: Other machines can import `inputs.sway_setup.nixosModules.default` and override `swaySetup.user`, `swaySetup.includeCreatorApps`, `swaySetup.includeShellTweaks`, or `swaySetup.includeTmux` cleanly without editing module source. Run `nix flake check` (after `git add`) to lint scripts, JSONs, and `fuzzel.ini`.

### Window placement

No `assign` rules — Firefox, Brave, and Chrome all open on whichever
workspace you are on, so links stay put.

## Troubleshooting

- `~/.config/sway/scripts/sway-doctor` (or `--repo` in this directory) runs all config, symlink, JSON, `fuzzel`, `sway -C`, and runtime checks.
- `sway -C -c ~/.config/sway/config` validates the sway config.
- `python3 -m json.tool ~/.config/waybar/config` validates the Waybar JSON.
- Missing binary warnings from `./install.sh` → rebuild with `nixos/sway.nix`.
- Double Waybar after reload → `Super+R` (`waybar-restart` kills `-wrapped` binaries correctly).
- `swaync.service` user unit is intentionally masked: sway itself autostarts
  `swaync -s ~/.config/swaync/style.css`, so the systemd duplicate only
  restart-looped (`start-limit-hit`). Unmask if you ever drop the `exec` line.
- `swayrd` socket stale → Alt+Tab/Super+Tab self-heal and restart the daemon.
- No wallpaper at login → drop images in `~/Pictures/wallpapers`, press `Super+W`.

## Keybindings (`Super` = Windows key, full list on `Super+/`)

| Keys | Action |
|---|---|
| Super+Return / D / E / B / C / N | Terminal / launcher / Files / browser / Code / Obsidian |
| ``Super+` `` | Dropdown scratchpad terminal |
| Super+Q, Super+F, Super+Shift+F | Close / fullscreen / focus mode (fullscreen + hide bar) |
| Super+Alt+R | Interactive resize mode (arrows/HJKL, Shift for 50px) |
| Super+1..0, Super+F11/F12 | Workspaces 1–12 (Shift moves windows; `Super+Shift+[` / `]` follows) |
| Super+Ctrl+Shift+Left/Right | Move current workspace to external monitor |
| Alt+Tab, Super+Tab, Super+Shift+Tab | Window switcher / workspace switcher / `sov` overview |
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

## Credits

Binnewbs/arch-hyprland and JaKooLit for the rice ideas; Catppuccin, SwayFX,
Waybar, swaync, wlogout, fuzzel, matugen, awww, swayr, ArtCraft crew.
