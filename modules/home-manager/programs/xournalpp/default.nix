{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.xournalpp;
in
{
  options.programs.xournalpp = {
    enable = mkEnableOption "Whether to install xournalpp";

  };

  config = mkDefaultRecursiveIf cfg.enable {
    home.packages = [
      (pkgs.texliveSmall.withPackages (ps: [
        ps.scheme-basic

        ps.latex
        ps.pdftex
        ps.preview
        ps.scontents
        ps.standalone
        ps.varwidth
        ps.xcolor
      ]))
      pkgs.xournalpp
    ];

    xdg.configFile =
      let
        tex-path = template: "${pkgs.xournalpp}/share/xournalpp/resources/${template}";
      in
      {
        "xournalpp/default_template.tex".source = tex-path "default_template.tex";
        "xournalpp/legacy_template.tex".source = tex-path "legacy_template.tex";
      };
  };
}
