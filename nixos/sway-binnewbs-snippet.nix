# =====================================================================
# Sway minimal packages snippet — paste into /etc/nixos/configuration.nix
# (merge the list into programs.sway.extraPackages), then:
#   sudo nixos-rebuild switch
#
# Prefer importing nixos/sway.nix directly (or inputs.sway_setup.nixosModules.default
# in flake.nix) so swayfx, swaylock-effects, fonts, portals, bash, and tmux
# are all wired declaratively.
# =====================================================================

  programs.sway.extraPackages = with pkgs; [
    matugen
    awww
    swaynotificationcenter
    wlogout
    pavucontrol
    blueman
    yazi
    hyprpicker
    wf-recorder
    gammastep
    celluloid
    file-roller
    libnotify
    nwg-look
    nwg-displays
    obs-studio
    kdePackages.kdenlive
    polkit_gnome
    swayr
    wshowkeys
    sov
    tesseract
    sway-audio-idle-inhibit
  ];
# Full importable version with every runtime dep — incl. the swayfx
# package (blur/shadows/rounding), swaylock-effects and the bar/lock
# fonts (grim/slurp/swappy, wl-clipboard/cliphist, pamixer/brightnessctl/
# playerctl, swayidle, ffmpeg, nautilus, etc.): see sway.nix in this
# directory. Prefer importing that over pasting this fragment.
