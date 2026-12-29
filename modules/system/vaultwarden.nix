{
  config,
  lib,
  settings,
  ...
}: let
  cfg = settings.systemSettings.vaultwarden or {enable = false;};
in {
  config = lib.mkIf cfg.enable {
    sops.secrets."vaultwarden-env" = {
      owner = "vaultwarden";
      group = "vaultwarden";
      mode = "0400";
    };

    services.vaultwarden = {
      enable = true;
      dbBackend = "sqlite";
      environmentFile = config.sops.secrets."vaultwarden-env".path;
      config = {
        SIGNUPS_ALLOWED = false;
        ROCKET_ADDRESS = "127.0.0.1";
        ROCKET_PORT = 8222;
        ROCKET_LOG = "critical";
      };
    };

    systemd.services.vaultwarden.after = ["sops-nix.service"];
  };
}
