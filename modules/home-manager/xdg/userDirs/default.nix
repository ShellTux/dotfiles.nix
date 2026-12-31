{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;
  inherit (config.home) homeDirectory;

  userDir = dir: "${homeDirectory}/${dir}";

  userDirs = {
    pt = {
      desktop = userDir "Área de Trabalho";
      documents = userDir "Documentos";
      download = userDir "Transferências";
      music = userDir "Música";
      pictures = userDir "Imagens";
      publicShare = userDir "Público";
      templates = userDir "Modelos";
      videos = userDir "Vídeos";
      extraConfig = {
        VAULT = userDir "Cofre";
        MAIL = config.accounts.email.maildirBasePath or (userDir "Mail");
        SERVER = "Servidor";
      };
    };
  };

  cfg = config.xdg.userDirs;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    xdg.userDirs = {
      inherit (userDirs.pt)
        desktop
        documents
        download
        music
        pictures
        publicShare
        templates
        videos
        extraConfig
        ;

      createDirectories = true;

      setSessionVariables = true;
    };
  };
}
