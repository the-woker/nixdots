{
  config,
  lib,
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

    services.mullvad-vpn = {
      enable = true;
      gui.enable = true;
    };

    sops.secrets.i2p_desktop_ssh = {};

    sops.templates."i2pd-tunnels.conf" = lib.mkIf (settings.hostname == "thinkpad") {
      owner = "i2pd";
      content = ''
        [desktop-ssh]
        type = client
        address = 127.0.0.1
        port = 2222
        destination = ${config.sops.placeholder.i2p_desktop_ssh}
      '';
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
          tunconf = config.sops.templates."i2pd-tunnels.conf".path;
        };
      serverTunnels = lib.mkIf (settings.hostname == "desktop") {
        ssh = {
          host = "127.0.0.1";
          port = 22;
          keys = "ssh-keys.dat";
        };
      };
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
        ${mullvadBin} dns set default || true

        ${mullvadBin} relay set tunnel-protocol wireguard || true
        ${mullvadBin} tunnel set wireguard --quantum-resistant off --mtu 1380 || true
        ${mullvadBin} relay set location ca van || true
      '';
    };
  };
}
