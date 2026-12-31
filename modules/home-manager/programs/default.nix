{ ... }:
let
  home-manager-program-import =
    path:
    {
      lib',
      ...
    }:
    let
      inherit (lib'.flake) mkFlavourOption;

      name = baseNameOf path;
    in
    {
      imports = [ path ];

      options.programs.${name} = {
        flavour = mkFlavourOption (path + "/flavours") "config1";
      };
    };
in
{
  imports =
    map home-manager-program-import [
      ./alacritty
      ./bat
      ./ghostty
      ./yazi
      ./yt-dlp
      ./zathura
    ]
    ++ [
      ./aerc
      ./bash
      ./bitwarden-desktop
      ./brave
      ./btop
      ./chromium
      ./delta
      ./diff-so-fancy
      ./direnv
      ./emacs
      ./eza
      ./fastfetch
      ./fd
      ./ffmpeg
      ./floorp
      ./fzf
      ./gemini-cli
      ./git
      ./htop
      ./hyprlock
      ./imv
      ./jellyfin
      ./keepassxc
      ./khal
      ./kitty
      ./man
      ./mpv
      ./ncmpcpp
      ./neovide
      ./newsboat
      ./nh
      ./nix-search-tv
      ./nixvim
      ./nix-your-shell
      ./nushell
      ./obs-studio
      ./oh-my-posh
      ./pgcli
      ./pgtui
      ./rofi
      ./ssh
      ./starship
      ./tealdeer
      ./thunar
      ./thunderbird
      ./tmux
      ./vesktop
      ./vim
      ./waybar
      ./wofi
      ./xournalpp
      ./zsh
    ];
}
