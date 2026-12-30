{
  lib,
  pkgs,
  config,
  settings,
  ...
}: let
  cfg = settings.systemSettings.beszel or {enable = false;};
in {
  config = lib.mkIf cfg.enable {
    services.beszel.hub = {
      enable = true;
      host = "127.0.0.1";
      port = 8090;
    };

    services.beszel.agent = {
      enable = true;
      environment = {
        PORT = "45876";
        KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGxNGL6A/JohsnJRK7xLzsnG2Y4nRjWxY23okSvjcSb4";
      };
      extraPath = [
        config.hardware.nvidia.package
        pkgs.pciutils
      ];
    };
  };
}
