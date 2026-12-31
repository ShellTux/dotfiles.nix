{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.keepassxc;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.keepassxc.settings = {
      GUI = {
        MinimizeOnClose = true;
        ShowTrayIcon = true;
      };

      Security = {
        ClearClipboard = true;
      };

      PasswordGenerator = {
        EASCII = true;
        Length = 64;
        LowerCase = true;
        Numbers = true;
        SpecialChars = true;
        UpperCase = true;
      };
    };
  };
}
