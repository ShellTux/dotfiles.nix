{ ... }: {
  boot.loader = {
    systemd-boot.extraEntries."ubuntu.conf" = ''
      title Ubuntu
      efi /EFI/ubuntu/shimx64.efi
    '';

    efi = {
      canTouchEfiVariables = true;
      # assuming /boot is the mount point of the  EFI partition in NixOS (as the installation section recommends).
      efiSysMountPoint = "/boot";
    };

    grub = {
      device = "nodev";
      devices = [ "nodev" ];
      efiSupport = true;
      useOSProber = true;
      fontSize = 32;
      extraEntries = ''
        menuentry "Reiniciar" {
          reboot
        }

        menuentry "Desligar" {
          halt
        }
      '';
    };
  };
}
