{
  description = "sway_setup — NixOS Sway rice: SwayFX + Islands Waybar, Matugen theming, recording studio";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      nixosModules.default = import ./nixos/sway.nix;

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          name = "sway_setup";
          packages = with pkgs; [
            # rice core
            matugen
            awww
            swaynotificationcenter
            wlogout
            waybar
            foot
            fuzzel
            kanshi
            # recording studio
            wf-recorder
            slurp
            # window switching / overlays
            swayr
            wshowkeys
            sov
            # lint / checks
            shellcheck
            jq
          ];
        };
      });

      checks = forAllSystems (pkgs: {
        lint =
          pkgs.runCommand "sway-setup-lint"
            {
              nativeBuildInputs = with pkgs; [
                bash
                jq
                fuzzel
                shellcheck
              ];
            }
            ''
              src=${./.}
              bash -n "$src/install.sh" "$src"/config/sway/scripts/*
              shellcheck -S warning "$src/install.sh" "$src"/config/sway/scripts/*
              jq empty "$src/config/waybar/configs/bintang-default"
              jq empty "$src/config/waybar/configs/compact"
              jq empty "$src/config/swaync/config.json"
              export HOME="$TMPDIR/home"
              export LC_ALL=C.UTF-8
              mkdir -p "$HOME/.config/fuzzel"
              cp "$src/config/fuzzel/colors.ini" "$HOME/.config/fuzzel/colors.ini"
              fuzzel --check-config --config="$src/config/fuzzel/fuzzel.ini"
              touch "$out"
            '';
      });
    };
}
