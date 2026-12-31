{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  base16Scheme = colorscheme: "${pkgs.base16-schemes}/share/themes/${colorscheme}.yaml";

  cfg = config.stylix;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    stylix = {
      base16Scheme = base16Scheme "catppuccin-mocha";
      polarity = "dark";
      imageScalingMode = "stretch";

      fonts = {
        monospace = {
          package = pkgs.jetbrains-mono;
          name = "JetBrains Mono";
        };
        sansSerif = {
          package = pkgs.nerd-fonts.jetbrains-mono;
          name = "JetBrainsMono Nerd Font Propo";
        };
        serif = {
          package = pkgs.dejavu_fonts;
          name = "DejaVu Serif";
        };
        emoji = {
          package = pkgs.noto-fonts-color-emoji;
          name = "Noto Color Emoji";
        };
      };

      icons = {
        enable = true;
        package = pkgs.catppuccin-papirus-folders.override {
          flavor = "mocha";
          accent = "green";
        };

        dark = "Papirus-Dark";
        light = "Papirus-Light";
      };

      cursor = {
        name = "Bibata-Modern-Classic";
        package = pkgs.bibata-cursors;
        size = 28;
      };

      opacity = {
        popups = 0.9;
        terminal = 0.85;
      };

      targets = {
        kde.enable = false;
        nixvim.enable = false;
        # Plasma manages Qt styling; Kvantum overrides break plasmashell/kwin
        qt.enable = false;
      };
    };

    # FIX: https://github.com/nix-community/stylix/issues/412
    xdg.systemDirs.config = [ "/etc/xdg" ];
  };
}
