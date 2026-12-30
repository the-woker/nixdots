{
  config,
  lib,
  pkgs,
  settings,
  ...
}: let
  cfg = settings.systemSettings.mullvad;
  mullvadBin = "${config.services.mullvad-vpn.package}/bin/mullvad";
  accountPath = config.sops.secrets."mullvad-account".path;
in {
  config = lib.mkIf cfg.enable {
    sops.secrets."mullvad-account" = {
      owner = "root";
      mode = "0400";
    };

    sops.secrets.i2p_desktop_ssh = {};

    networking.networkmanager = {
      enable = true;
      dns = "systemd-resolved";
    };

    sops.templates."i2pd-tunnels.conf" = lib.mkIf (settings.hostname == "thinkpad") {
      mode = "0400";
      content = ''
        [desktop-ssh]
        type = client
        address = 127.0.0.1
        port = 2222
        destination = ${config.sops.placeholder.i2p_desktop_ssh}
      '';
    };

    services.mullvad-vpn = {
      enable = true;
      gui.enable = true;
    };

    boot.tmp = lib.mkIf (settings.hostname == "desktop") {
      useTmpfs = true;
      tmpfsSize = "16G";
    };

    services.i2pd = {
      enable = true;
      settings =
        {
          http.enabled = true;
          httpproxy.enabled = true;
          socksproxy.enabled = true;
        }
        // lib.optionalAttrs (settings.hostname == "thinkpad") {
          tunnelsdir = "/tmp/tunnels.d";
        };
      serverTunnels = lib.mkIf (settings.hostname == "desktop") {
        ssh = {
          host = "127.0.0.1";
          port = 22;
          keys = "ssh-keys.dat";
        };
      };
    };

    systemd.services.i2pd = lib.mkIf (settings.hostname == "thinkpad") {
      after = ["sops-nix.service"];
      serviceConfig.ExecStartPre = [
        "+${pkgs.coreutils}/bin/install -d -m 0755 /tmp/tunnels.d"
        "+${pkgs.coreutils}/bin/install -m 0444 ${config.sops.templates."i2pd-tunnels.conf".path} /tmp/tunnels.d/desktop-ssh.conf"
      ];
    };

    systemd.services."mullvad-setup" = {
      description = "Declarative Mullvad VPN configuration";
      after = ["mullvad-daemon.service" "sops-nix.service"];
      wants = ["mullvad-daemon.service"];
      wantedBy = ["multi-user.target"];
      restartIfChanged = true;
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        for i in $(seq 1 15); do
          if ${mullvadBin} status >/dev/null 2>&1; then
            break
          fi
          sleep 1
        done

        ACCOUNT_NUMBER=$(tr -d '[:space:]' < "${accountPath}" 2>/dev/null || true)
        CURRENT_ACCOUNT=$(${mullvadBin} account get 2>/dev/null | awk '/Mullvad account:/ {print $3}' || true)

        if [ -n "$ACCOUNT_NUMBER" ] && [ "$CURRENT_ACCOUNT" != "$ACCOUNT_NUMBER" ]; then
          ${mullvadBin} account login "$ACCOUNT_NUMBER" || true
        fi

        ${mullvadBin} auto-connect set on || true
        ${mullvadBin} lockdown-mode set on || true
        ${mullvadBin} lan set allow || true
        ${mullvadBin} dns set custom 1.1.1.1 9.9.9.9 || true

        ${mullvadBin} relay set tunnel-protocol wireguard || true
        ${mullvadBin} tunnel set wireguard --quantum-resistant off --mtu 1380 || true
        ${mullvadBin} relay set location ca van || true
      '';
    };
  };
}
