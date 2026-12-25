{
  config,
  lib,
  pkgs,
  settings,
  ...
}: let
  cfg = settings.systemSettings.qbittorrent or {enable = false;};
  secretPath = config.sops.secrets."qbittorrent-password".path;
  confFile = "/var/lib/qbittorrent/qBittorrent/config/qBittorrent.conf";
in {
  config = lib.mkIf cfg.enable {
    sops.secrets."qbittorrent-password" = {
      owner = "ratjerky";
      mode = "0400";
    };

    systemd.services.qbittorrent = {
      after = ["mullvad-setup.service" "sops-nix.service"];
      wants = ["mullvad-setup.service"];
      preStart = lib.mkAfter ''
        HASH=$(${pkgs.coreutils}/bin/tr -d '\r\n' < ${secretPath})
        ${pkgs.gnused}/bin/sed -i '/^WebUI\\Password_PBKDF2=/d' ${confFile}
        ${pkgs.gnused}/bin/sed -i "/^\[Preferences\]/a WebUI\\\\Password_PBKDF2=\"$HASH\"" ${confFile}
      '';
    };

    services.qbittorrent = {
      enable = true;
      user = "ratjerky";
      group = "users";
      webuiPort = 8080;
      openFirewall = false;

      serverConfig = {
        Preferences = {
          Connection = {
            Interface = "wg0-mullvad";
            InterfaceName = "wg0-mullvad";
          };
          WebUI = {
            Address = "*";
            Username = "ratjerky";
            LocalHostAuth = true;
          };
        };
        BitTorrent = {
          Session = {
            DefaultSavePath = "/home/ratjerky/Downloads";
            Interface = "wg0-mullvad";
            InterfaceName = "wg0-mullvad";
            BTProtocol = "TCP";
            Encryption = 0;
            MaxConnections = 500;
            MaxConnectionsPerTorrent = 100;
            MaxUploads = 20;
            MaxUploadsPerTorrent = 4;
            GlobalMaxSeedingMinutes = -1;
          };
        };
      };
    };
  };
}
