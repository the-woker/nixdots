{
  config,
  lib,
  pkgs,
  settings,
  ...
}: let
  cfg = settings.systemSettings.tailscale or {enable = true;};
  mullvadEnabled = settings.systemSettings.mullvad.enable or false;

  mullvadTailscaleFix = pkgs.writeShellScript "mullvad-tailscale-fix" ''
    ${pkgs.iproute2}/bin/ip rule show | grep -q '45:.*to 100.64.0.0/10 lookup 52' || \
      ${pkgs.iproute2}/bin/ip rule add to 100.64.0.0/10 lookup 52 priority 45 2>/dev/null || true

    MANGLE=$(${pkgs.nftables}/bin/nft list chain inet mullvad mangle 2>/dev/null || true)
    echo "$MANGLE" | grep -q '100.64.0.0/10' || \
      ${pkgs.nftables}/bin/nft insert rule inet mullvad mangle ip daddr 100.64.0.0/10 ct mark set 0x00000f41 meta mark set 0x6d6f6c65 2>/dev/null || true

    NAT=$(${pkgs.nftables}/bin/nft list chain inet mullvad nat 2>/dev/null || true)
    echo "$NAT" | grep -q 'oifname "tailscale0" accept' || \
      ${pkgs.nftables}/bin/nft insert rule inet mullvad nat oifname "tailscale0" accept 2>/dev/null || true

    RULES=$(${pkgs.nftables}/bin/nft list table inet mullvad 2>/dev/null || true)
    echo "$RULES" | grep -q 'meta mark 0x6d6f6c65 accept' || \
      ${pkgs.nftables}/bin/nft insert rule inet mullvad output meta mark 0x6d6f6c65 accept 2>/dev/null || true
    echo "$RULES" | grep -q 'ct mark 0x6d6f6c65 accept' || \
      ${pkgs.nftables}/bin/nft insert rule inet mullvad input ct mark 0x6d6f6c65 accept 2>/dev/null || true
    echo "$RULES" | grep -q 'iifname "tailscale0"' || \
      ${pkgs.nftables}/bin/nft insert rule inet mullvad input iifname "tailscale0" accept 2>/dev/null || true
    echo "$RULES" | grep -q 'oifname "tailscale0"' || \
      ${pkgs.nftables}/bin/nft insert rule inet mullvad output oifname "tailscale0" accept 2>/dev/null || true

    ${pkgs.systemd}/bin/resolvectl dns tailscale0 100.100.100.100 2>/dev/null || true
    ${pkgs.systemd}/bin/resolvectl domain tailscale0 '~ts.net' 2>/dev/null || true
  '';
in {
  config = lib.mkIf cfg.enable {
    services.resolved.enable = true;

    systemd.services.tailscale-dns-fix = {
      description = "Configure systemd-resolved split DNS for Tailscale";
      after = ["tailscaled.service" "systemd-resolved.service"];
      requires = ["tailscaled.service" "systemd-resolved.service"];
      wantedBy = ["tailscaled.service"];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStartPre = "${pkgs.coreutils}/bin/sleep 3";
        ExecStart = "${pkgs.systemd}/bin/resolvectl dns tailscale0 100.100.100.100";
        ExecStartPost = "${pkgs.systemd}/bin/resolvectl domain tailscale0 '~ts.net'";
      };
    };

    services.tailscale = {
      enable = true;
      openFirewall = true;
    };

    programs.mosh.enable = true;

    networking.firewall = {
      trustedInterfaces = ["tailscale0"];
      checkReversePath = false;
    };

    systemd.services.tailscaled = lib.mkIf mullvadEnabled {
      after = ["mullvad-daemon.service" "mullvad-setup.service"];
      wants = ["mullvad-daemon.service"];
      serviceConfig = {
        ExecStart = lib.mkForce [
          ""
          "${config.services.mullvad-vpn.package}/bin/mullvad-exclude ${pkgs.tailscale}/bin/tailscaled --state=/var/lib/tailscale/tailscaled.state --socket=/run/tailscale/tailscaled.sock --port=${toString config.services.tailscale.port}"
        ];
        ExecStartPost = "${pkgs.bash}/bin/bash -c 'sleep 2; ${mullvadTailscaleFix}'";
      };
    };

    systemd.services.mullvad-tailscale-nft = lib.mkIf mullvadEnabled {
      description = "Maintain Mullvad nftables exceptions for Tailscale";
      after = ["mullvad-daemon.service" "mullvad-setup.service" "tailscaled.service"];
      wantedBy = ["multi-user.target" "mullvad-setup.service"];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = mullvadTailscaleFix;
      };
    };

    systemd.timers.mullvad-tailscale-nft = lib.mkIf mullvadEnabled {
      wantedBy = ["timers.target"];
      timerConfig = {
        OnBootSec = "10s";
        OnUnitActiveSec = "30s";
      };
    };
  };
}
