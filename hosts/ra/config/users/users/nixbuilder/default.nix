{ ... }: {
  users.users.nixbuilder = {
    isNormalUser = true;
    createHome = true;
    home = "/home/nixbuilder";
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINf0joUikbTF4M3Oz5xigdOaal2fEMTcWKebLLyxbM9B nixbuilder@ra-portal.duckdns.org"
    ];
  };

  nix.settings = {
    trusted-users = [ "nixbuilder" ];
    max-jobs = "auto";
  };
}
