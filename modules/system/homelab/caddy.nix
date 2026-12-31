{
  config,
  lib,
  settings,
  ...
}: let
  cfg = settings.systemSettings.caddy or {enable = false;};
in {
  config = lib.mkIf cfg.enable {
    sops.templates."caddy-env" = {
      owner = "caddy";
      group = "caddy";
      mode = "0400";
      content = ''
        TAILSCALE_DNS=${config.sops.placeholder."tailscale-dns"}
      '';
    };

    services.tailscale.permitCertUid = "caddy";
    systemd.services.caddy = {
      after = ["tailscaled.service" "sops-nix.service"];
      wants = ["tailscaled.service"];
    };
    services.caddy = {
      enable = true;
      openFirewall = false;
      environmentFile = config.sops.templates."caddy-env".path;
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

          handle /lidarr* {
            reverse_proxy localhost:8686
          }

          handle /slskd* {
            reverse_proxy localhost:5030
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

        "${config.networking.hostName}.{$TAILSCALE_DNS}:8445".extraConfig = ''
          tls {
            get_certificate tailscale
          }
          reverse_proxy localhost:5000
        '';
        "${config.networking.hostName}.{$TAILSCALE_DNS}:8444".extraConfig = ''
          tls {
            get_certificate tailscale
          }
          encode zstd gzip
          handle /api* {
            reverse_proxy localhost:3001
          }
          handle {
            reverse_proxy localhost:8000
          }
        '';

        "${config.networking.hostName}.{$TAILSCALE_DNS}:8446".extraConfig = ''
          tls {
            get_certificate tailscale
          }
          reverse_proxy localhost:3000
        '';
        "${config.networking.hostName}.{$TAILSCALE_DNS}:8447".extraConfig = ''
          tls {
            get_certificate tailscale
          }
          reverse_proxy localhost:8090
        '';

        "${config.networking.hostName}.{$TAILSCALE_DNS}:8448".extraConfig = ''
          tls {
            get_certificate tailscale
          }
          encode zstd gzip
          reverse_proxy localhost:3002
        '';
      };
    };
  };
}
