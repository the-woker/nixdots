{
  config,
  lib,
  settings,
  ...
}: let
  cfg = settings.systemSettings.caddy or {enable = false;};
in {
  config = lib.mkIf cfg.enable {
    sops.secrets.caddy = {
      owner = "caddy";
      group = "caddy";
      mode = "0400";
    };
    services.tailscale.permitCertUid = "caddy";
    systemd.services.caddy = {
      after = ["tailscaled.service" "sops-nix.service"];
      wants = ["tailscaled.service"];
    };
    services.caddy = {
      enable = true;
      openFirewall = false;
      environmentFile = config.sops.secrets.caddy.path;
      virtualHosts = {
        "${config.networking.hostName}.{$TAILSCALE_DNS}".extraConfig = ''
          tls {
            get_certificate tailscale
          }
          handle /jellyfin* {
            reverse_proxy localhost:8096
          }
          handle /sonarr* {
            reverse_proxy localhost:8989
          }
          handle /radarr* {
            reverse_proxy localhost:7878
          }
          handle /prowlarr* {
            reverse_proxy localhost:9696
          }
          redir /qbit /qbit/ permanent
          handle_path /qbit/* {
            reverse_proxy localhost:8080
          }
          handle {
            reverse_proxy localhost:5055
          }
        '';

        "${config.networking.hostName}.{$TAILSCALE_DNS}:8443".extraConfig = ''
          tls {
            get_certificate tailscale
          }
          encode zstd gzip
          reverse_proxy localhost:8222 {
            header_up X-Real-IP {remote_host}
          }
        '';
      };
    };
  };
}
