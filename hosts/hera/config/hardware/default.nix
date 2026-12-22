{ ... }: {
  hardware.bluetooth = {
    powerOnBoot = false;
    settings.General.Experimental = true;
  };
}
