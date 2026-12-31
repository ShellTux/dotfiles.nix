{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib)
    mkOption
    mapAttrs
    ;
  inherit (lib.types) listOf enum;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  chromium-extensions = mapAttrs (_extension: id: { inherit id; }) {
    bitwarden = "nngceckbapebfimnlniiiahkandclblb";
    dark-reader = "eimadpbcbfnmbkopoojfekhnkhdbieeh";
    ff2mpv = "ephjcajbkgplkjmelpglennepbpmdpjg";
    material-icons-for-github = "bggfcpfjbdkhfhfmkjpbhnkhnpjjeomc";
    return-youtube-dislike = "gebbhagfogifgggkldgodflihgfeippi";
    search-by-image = "cnojnbdhbhnkbcieeekonklommdnndci";
    sponsorblock-for-youtube = "mnjggcdmjocbbbhaepdhchncahnbgone";
    ublock-origin = "cjpalhdlnbpafiamejdnhcphjbkeiagm";
    vimium = "dbepggeogbaibhgnhhndojpepiihcmeb";
    xbrowsersync = "lcbjdhceifofjlpecfpeimnnphbcjgnc";
  };

  cfg = config.programs.chromium;
in
{
  options.programs.chromium = {
    flavors = mkOption {
      description = "Which flavors of chromium to enable";
      type = listOf (enum [
        "brave"
        "chromium"
        "google-chrome"
        "google-chrome-beta"
        "google-chrome-dev"
        "ungoogled-chromium"
        "vivaldi"
      ]);
      default = [ ];
    };
  };

  config = {
    programs.chromium = mkDefaultRecursiveIf cfg.enable {
      package = pkgs.brave;

      commandLineArgs = [
        "--ozone-platform-hint=auto"
      ];

      extensions = [
        chromium-extensions.bitwarden
        chromium-extensions.dark-reader
        chromium-extensions.ff2mpv
        chromium-extensions.material-icons-for-github
        chromium-extensions.return-youtube-dislike
        chromium-extensions.search-by-image
        chromium-extensions.sponsorblock-for-youtube
        chromium-extensions.ublock-origin
        chromium-extensions.vimium
        chromium-extensions.xbrowsersync
      ];
    };

    # home.packages = map (
    #   pkg:
    #   pkgs.${pkg}.override {
    #     commandLineArgs = "--ozone-platform-hint=auto";
    #   }
    # ) (filter (pkg: pkg.meta.mainProgram != cfg.package.meta.mainProgram) cfg.flavors);
  };
}
