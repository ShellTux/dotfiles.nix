{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (builtins) listToAttrs;
  inherit (lib) mkIf pipe range;
  inherit (config) leader;
in
mkIf (config.flavour == "config1") {
  settings = {
    background_opacity = 0.85;
    cursor_shape = "block";
    cursor_text_color = "background";
    cursor_trail = 50;
    dim_opacity = "0.75";
    disable_ligatures = "cursor";
    enabled_layouts = "splits:split_axis=horizontal,stack,tall";
    hide_window_decorations = true;
    scrollback_pager = ''
      vim -u NONE -
        \ -c 'w! /tmp/kitty_scrollback'
        \ -c 'term ++curwin cat /tmp/kitty_scrollback'
        \ -c "set clipboard=unnamed"
        \ -c "hi Normal ctermbg=235"
        \ -c "nnoremap Y y$"
        \ -c "tnoremap i ZQ"'';
    selection_background = "#fffacd";
    selection_foreground = "#000000";
    shell_integration = "no-rc";
    symbol_map = "U+e000-U+e00a,U+e0a0-U+e0a2,U+e0b0-U+e0b3,U+e0a3-U+e0a3,U+e0b4-U+e0c8,U+e0cc-U+e0d2,U+e0d4-U+e0d4,U+e0d6-U+e0d7,U+e5fa-U+e6b2,U+e700-U+e7c5,U+f000-U+f2e0,U+e200-U+e2a9,U+f400-U+f4a8,U+2665-U+2665,U+26A1-U+26A1,U+f27c-U+f27c,U+f300-U+f372,U+23fb-U+23fe,U+2b58-U+2b58,U+f0001-U+f0010,U+e300-U+e3eb Symbols Nerd Font";
    tab_bar_filter = "session:~ or session:^$";
    tab_bar_style = "powerline";
    tab_title_template = "{fmt.fg.red}{bell_symbol}{activity_symbol}{fmt.fg.tab}{tab.last_focused_progress_percent}{session_name + ': ' if session_name else ''}{index}: {tab.active_wd.split('/')[-1]} ({tab.active_exe})";
    update_check_interval = 0;
  };

  actionAliases = {
    launch_tab = "launch --cwd=current --type=tab";
    launch_window = "launch --cwd=current --type=os-window";
  };

  environment = { };

  font = {
    name = "JetBrains Mono";
    size = 12;
  };

  runtimePkgs = [ pkgs.jetbrains-mono ];

  keybindings = {
    "${leader}>c" = "new_tab_with_cwd";
    "${leader}>shift+c" = "launch --type=tab --cwd=current --add-to-session=.";
    "${leader}>n" = "next_tab";
    "${leader}>p" = "previous_tab";
    "${leader}>," = "set_tab_title";

    # Workspaces (sessions)
    "${leader}>s" = "goto_session";
    "${leader}>shift+s" = "save_as_session --use-foreground-process";
    "${leader}>w" = "goto_session -1";
    "${leader}>shift+w" = "close_session .";

    "shift+down" = "new_tab_with_cwd";
    "shift+left" = "previous_tab";
    "shift+right" = "next_tab";

    "${leader}>|" = "launch --location=vsplit --cwd=current";
    "${leader}>%" = "launch --location=vsplit --cwd=current";
    "${leader}>-" = "launch --location=hsplit --cwd=current";

    "${leader}>h" = "neighboring_window left";
    "${leader}>j" = "neighboring_window down";
    "${leader}>k" = "neighboring_window up";
    "${leader}>l" = "neighboring_window right";
    "ctrl+h" = "neighboring_window left";
    "ctrl+j" = "neighboring_window down";
    "ctrl+k" = "neighboring_window up";
    "ctrl+l" = "neighboring_window right";
    "ctrl+left" = "move_tab_backward";
    "ctrl+right" = "move_tab_forward";
    "${leader}>x" = "close_window";

    "${leader}>alt+h" = "resize_window narrower";
    "${leader}>alt+l" = "resize_window wider";
    "${leader}>alt+j" = "resize_window shorter";
    "${leader}>alt+k" = "resize_window taller";
    "${leader}>shift+h" = "resize_window narrower 3";
    "${leader}>shift+l" = "resize_window wider 3";
    "${leader}>shift+j" = "resize_window shorter 3";
    "${leader}>shift+k" = "resize_window taller 3";
    "${leader}>=" = "resize_window reset";

    "${leader}>z" = "combine : toggle_layout stack : scroll_prompt_to_bottom";
    "${leader}>[" = "show_scrollback";
    "${leader}>]" = "paste_from_clipboard";

    "alt+left" = "send_text all \\x1bb";
    "alt+right" = "send_text all \\x1bf";
  }
  // pipe (range 1 9) [
    (map toString)
    (map (tab: {
      name = "${leader}>${tab}";
      value = "goto_tab ${tab}";
    }))
    listToAttrs
  ];
}
