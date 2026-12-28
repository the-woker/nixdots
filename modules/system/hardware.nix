{
  hardware = {
    enableAllFirmware = true;
    graphics.enable = true;
  };
  services.hardware.openrgb = {
    enable = true;
    motherboard = "intel";
  };

  nixpkgs.config.allowUnfree = true;
  programs.xwayland.enable = true;

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 16 * 1024;
      randomEncryption.enable = true;
    }
  ];
}
