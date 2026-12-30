{
  config,
  lib,
  settings,
  ...
}: let
  cfg = settings.systemSettings.opengym or {enable = false;};
in {
  config = lib.mkIf cfg.enable {
    sops.templates."opengym-env" = {
      owner = "root";
      mode = "0400";
      content = ''
        RP_ID=${config.networking.hostName}.${config.sops.placeholder."tailscale-dns"}
        ORIGIN=https://${config.networking.hostName}.${config.sops.placeholder."tailscale-dns"}:8444
      '';
    };

    virtualisation.oci-containers = {
      backend = "podman";
      containers = {
        opengym-api = {
          image = "ghcr.io/duartesantos8/opengym-api:latest";
          ports = ["127.0.0.1:3001:3000"];
          environmentFiles = [config.sops.templates."opengym-env".path];
          environment = {
            TZ = "America/Vancouver";
            PORT = "3000";
            DATA_DIR = "/data";
            TRUST_PROXY = "1";
            PASSWORD_LOGIN = "1";
            FIRST_USER_ADMIN = "1";
          };
          volumes = [
            "/var/lib/opengym/data:/data"
          ];
        };

        opengym-web = {
          image = "ghcr.io/duartesantos8/opengym-web:latest";
          ports = ["127.0.0.1:8000:8080"];
          environment = {
            NGINX_PORT = "8080";
          };
        };
      };
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/opengym/data 0755 1000 1000 -"
    ];

    systemd.services.podman-opengym-api.after = ["sops-nix.service"];
  };
}
