{ pkgs, ... }: {
  users.users = {
    luisgois = {
      isNormalUser = true;
      description = "Luís Góis";
      extraGroups = [
        "networkmanager"
        "wheel"
      ];
      initialPassword = "123456";
      shell = pkgs.zsh;
    };
  };
}
