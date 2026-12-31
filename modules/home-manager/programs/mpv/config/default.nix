{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.mpv;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = {
    programs.mpv = mkDefaultRecursiveIf cfg.enable {
      config = {
        # Audio
        volume = 50;
        ao = "pipewire,pulse,alsa";

        # Subtitles
        slang = "por-PT,pt-PT,pt,por,por-BR,pt-BR,eng,en,jpn,ja";
        subs-with-matching-audio = "yes";
        # ISO 639 language codes source:
        # https://www.loc.gov/standards/iso639-2/php/code_list.php
        # https://en.wikipedia.org/wiki/List_of_ISO_639-1_codes

        # Screenshot
        screenshot-template = "%F_%P";
        # screenshot-directory = "~/Imagens/MPV Screenshots";

        osd-font-size = 20;
        sub-font-size = 34;

        msg-color = true;
        msg-module = true;
      };
    };
  };
}
