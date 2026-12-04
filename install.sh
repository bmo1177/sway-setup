#!/usr/bin/env bash
# sway_setup — installer for NixOS + Sway.
# Backs up current ~/.config pieces first, installs dotfiles via copy (default)
# or live symlinks (--link), sets executable bits, repairs Waybar symlinks,
# links ~/.local/bin/sway-inhibit-toggle, and checks dependencies.
# Safe to re-run: each run backs up to a new timestamped directory.
set -euo pipefail

MODE="copy"
case "${1:-}" in
    --link) MODE="link" ;;
    --copy|"") MODE="copy" ;;
    --help|-h)
        cat <<'HELP'
Usage: ./install.sh [--copy|--link]
  --copy  Copy config/ into ~/.config (default; safe isolated copy)
  --link  Symlink ~/.config/<dir> -> repo/config/<dir> (zero drift for live editing;
          note that Super+W matugen writes will update tracked theme files in repo)
HELP
        exit 0
        ;;
    *)
        echo "Unknown option: $1 (try --help)" >&2
        exit 2
        ;;
esac

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

echo "==> Backing up current ~/.config pieces to $BACKUP"
mkdir -p "$BACKUP"
for src in "$REPO"/config/*/; do
    name="$(basename "$src")"
    if [ -e "$HOME/.config/$name" ] || [ -L "$HOME/.config/$name" ]; then
        cp -a "$HOME/.config/$name" "$BACKUP/"
        echo "    saved $name"
    fi
done
if [ -e "$HOME/.local/bin/sway-inhibit-toggle" ] || [ -L "$HOME/.local/bin/sway-inhibit-toggle" ]; then
    mkdir -p "$BACKUP/local-bin"
    cp -a "$HOME/.local/bin/sway-inhibit-toggle" "$BACKUP/local-bin/"
    echo "    saved sway-inhibit-toggle"
fi

echo "==> Installing rice ($MODE mode) from $REPO/config"
mkdir -p "$HOME/.config"

LIVE_FILES=(
    sway/colors
    waybar/colors.css
    foot/colors.ini
    fuzzel/colors.ini
    gtk-3.0/colors.css
    gtk-4.0/colors.css
    starship/starship.toml
    fzf/colors.sh
    tmux/theme.conf
)

if [ "$MODE" = "link" ]; then
    chmod +x "$REPO"/config/sway/scripts/* 2>/dev/null || true
    for src in "$REPO"/config/*/; do
        name="$(basename "$src")"
        rm -rf "$HOME/.config/$name"
        ln -sfn "${src%/}" "$HOME/.config/$name"
        echo "    linked $name -> ${src%/}"
    done
else
    # Preserve the wallpaper symlink + live matugen outputs across copy reinstalls.
    PRESERVED_TMP="$(mktemp -d)"
    if [ -L "$HOME/.config/sway/current_wallpaper" ]; then
        cp -a "$HOME/.config/sway/current_wallpaper" "$PRESERVED_TMP/current_wallpaper-link"
    fi
    for f in "${LIVE_FILES[@]}"; do
        if [ -f "$HOME/.config/$f" ]; then
            mkdir -p "$PRESERVED_TMP/$(dirname "$f")"
            cp -a "$HOME/.config/$f" "$PRESERVED_TMP/$f"
        fi
    done
    if [ -d "$HOME/.config/tmux/plugins/catppuccin" ]; then
        mkdir -p "$PRESERVED_TMP/tmux/plugins"
        cp -a "$HOME/.config/tmux/plugins/catppuccin" "$PRESERVED_TMP/tmux/plugins/"
    fi
    for src in "$REPO"/config/*/; do
        name="$(basename "$src")"
        rm -rf "$HOME/.config/$name"
        cp -a "${src%/}" "$HOME/.config/$name"
        echo "    installed $name"
    done
    if [ -e "$PRESERVED_TMP/current_wallpaper-link" ]; then
        cp -a "$PRESERVED_TMP/current_wallpaper-link" "$HOME/.config/sway/current_wallpaper"
        echo "    preserved current_wallpaper -> $(readlink "$HOME/.config/sway/current_wallpaper")"
    fi
    for f in "${LIVE_FILES[@]}"; do
        if [ -f "$PRESERVED_TMP/$f" ]; then
            mkdir -p "$HOME/.config/$(dirname "$f")"
            cp -a "$PRESERVED_TMP/$f" "$HOME/.config/$f"
        fi
    done
    if [ -d "$PRESERVED_TMP/tmux/plugins/catppuccin" ]; then
        mkdir -p "$HOME/.config/tmux/plugins"
        cp -a "$PRESERVED_TMP/tmux/plugins/catppuccin" "$HOME/.config/tmux/plugins/"
    fi
    echo "    preserved live theme (if any)"
    rm -rf "$PRESERVED_TMP"
    chmod +x "$HOME/.config/sway/scripts/"* 2>/dev/null || true
fi

echo "==> Local bin link"
mkdir -p "$HOME/.local/bin"
ln -sfn "$HOME/.config/sway/scripts/sway-inhibit-toggle" "$HOME/.local/bin/sway-inhibit-toggle"
echo "    linked ~/.local/bin/sway-inhibit-toggle"

echo "==> Waybar active config/style symlinks"
if [ -d "$HOME/.config/waybar/configs" ]; then
    default_cfg="$(basename "$(readlink "$REPO/config/waybar/config")")"
    if [ -f "$HOME/.config/waybar/config" ] && [ ! -L "$HOME/.config/waybar/config" ]; then
        ln -sfn "configs/$default_cfg" "$HOME/.config/waybar/config"
    fi
fi
if [ -d "$HOME/.config/waybar/styles" ]; then
    default_style="$(basename "$(readlink "$REPO/config/waybar/style.css")")"
    if [ -f "$HOME/.config/waybar/style.css" ] && [ ! -L "$HOME/.config/waybar/style.css" ]; then
        ln -sfn "styles/$default_style" "$HOME/.config/waybar/style.css"
    fi
    echo "    config -> $(readlink "$HOME/.config/waybar/config")"
    echo "    style.css -> $(readlink "$HOME/.config/waybar/style.css")"
fi

echo "==> Picture folders"
mkdir -p "$HOME/Pictures/wallpapers" "$HOME/Pictures/Screenshots" "$HOME/Videos/screencasts"
if [ -z "$(ls -A "$HOME/Pictures/wallpapers" 2>/dev/null)" ]; then
    echo "    (!!) drop images into ~/Pictures/wallpapers, then press Super+W to pick one"
elif [ ! -e "$HOME/.config/sway/current_wallpaper" ]; then
    wall_count="$(find "$HOME/Pictures/wallpapers" -maxdepth 1 -type f | wc -l)"
    echo "    (!!) $wall_count wallpapers found, none selected — press Super+W to pick one"
fi

echo "==> Running sway-doctor"
"$HOME/.config/sway/scripts/sway-doctor" || true

cat <<NEXT

Done. Backup saved to: $BACKUP
Remaining manual steps (if first install or module updated):
  1. System packages: import nixos/sway.nix in /etc/nixos/configuration.nix
     (or flake input inputs.sway_setup.nixosModules.default), then:
       sudo nixos-rebuild switch
  2. Flatpak: flatpak remote-add --user flathub, then install your apps.
  3. Reload Sway (Super+Shift+C) or log out -> pick Sway -> log back in.
  4. Super+W picks wallpaper + theme. Super+/ shows every shortcut.
NEXT
