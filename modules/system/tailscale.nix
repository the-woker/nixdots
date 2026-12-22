{
  config,
  lib,
  pkgs,
  settings,
  ...
}: let
  cfg = settings.systemSettings.tailscale or {enable = true;};
  mullvadEnabled = settings.systemSettings.mullvad.enable or false;
in {
  config = lib.mkIf cfg.enable {
    services.tailscale = {
      enable = true;
      openFirewall = true;
    };

    programs.mosh.enable = true;

    networking.firewall = {
      trustedInterfaces = ["tailscale0"];
      checkReversePath = "loose";
    };

    systemd.services.tailscaled = lib.mkIf mullvadEnabled {
      after = ["mullvad-daemon.service" "mullvad-setup.service"];
      wants = ["mullvad-daemon.service"];
      serviceConfig = {
        ExecStart = lib.mkForce [
          ""
          "${config.services.mullvad-vpn.package}/bin/mullvad-exclude ${pkgs.tailscale}/bin/tailscaled --state=/var/lib/tailscale/tailscaled.state --socket=/run/tailscale/tailscaled.sock --port=${toString config.services.tailscale.port}"
        ];
        ExecStartPost = "${pkgs.bash}/bin/bash -c 'sleep 2; ${pkgs.nftables}/bin/nft insert rule inet mullvad input iifname \"tailscale0\" accept 2>/dev/null || true; ${pkgs.nftables}/bin/nft insert rule inet mullvad output oifname \"tailscale0\" accept 2>/dev/null || true; ${pkgs.nftables}/bin/nft insert rule inet mullvad output udp dport 41641 accept 2>/dev/null || true; ${pkgs.nftables}/bin/nft insert rule inet mullvad input udp sport 41641 accept 2>/dev/null || true'";
      };
    };
  };
}
