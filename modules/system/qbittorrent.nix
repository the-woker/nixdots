{
  lib,
  settings,
  ...
}: let
  cfg = settings.systemSettings.qbittorrent or {enable = false;};
in {
  config = lib.mkIf cfg.enable {
    systemd.services.qbittorrent = {
      after = ["mullvad-setup.service"];
      wants = ["mullvad-setup.service"];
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
            Password_PBKDF2 = "@ByteArray(...)";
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
