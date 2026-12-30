{
  lib,
  settings,
  ...
}: let
  cfg = settings.systemSettings.adguardhome or {enable = false;};
  tailscaleIp = "100.76.32.123";
in {
  config = lib.mkIf cfg.enable {
    services.adguardhome = {
      enable = true;
      openFirewall = false;
      mutableSettings = true;
      settings = {
        http = {
          address = "127.0.0.1:3000";
        };
        dns = {
          bind_hosts = [
            "127.0.0.1"
            tailscaleIp
          ];
          port = 53;
          upstream_dns = [
            "https://quad9.net"
            "https://cloudflare-dns.com"
          ];
        };
      };
    };

    systemd.services.adguardhome = {
      after = ["tailscaled.service"];
      wants = ["tailscaled.service"];
    };
  };
}
