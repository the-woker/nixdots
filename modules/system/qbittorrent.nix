{
  config,
  lib,
  pkgs,
  settings,
  ...
}: let
  cfg = settings.systemSettings.qbittorrent or {enable = false;};
  secretPath = config.sops.secrets."qbittorrent-password".path;
  confFile = "/var/lib/qBittorrent/qBittorrent/config/qBittorrent.conf";
in {
  config = lib.mkIf cfg.enable {
    sops.secrets."qbittorrent-password" = {
      owner = "ratjerky";
      mode = "0400";
    };

    systemd.tmpfiles.rules = [
      "d /home/ratjerky/Downloads 0755 ratjerky users -"
      "d /home/ratjerky/Videos 0755 ratjerky users -"
      "d /home/ratjerky/Videos/Shows 0755 ratjerky users -"
    ];

    systemd.services.qbittorrent = {
      after = ["mullvad-setup.service" "sops-nix.service"];
      wants = ["mullvad-setup.service"];
      serviceConfig = {
        ProtectHome = lib.mkForce false;
        ReadWritePaths = [
          "/home/ratjerky/Downloads"
          "/home/ratjerky/Videos"
        ];
        ExecStartPre = lib.mkAfter [
          (pkgs.writeShellScript "qbittorrent-inject-password" ''
            ${pkgs.python3}/bin/python3 -c '
            import pathlib
            bs = chr(92)
            conf_path = pathlib.Path("${confFile}")
            secret = pathlib.Path("${secretPath}").read_text().strip()
            lines = [l for l in conf_path.read_text().splitlines() if not l.startswith(f"WebUI{bs}Password_PBKDF2=")]
            out = []
            for l in lines:
                out.append(l)
                if l.strip() == f"WebUI{bs}Username=ratjerky":
                    out.append(f"WebUI{bs}Password_PBKDF2={secret}")
            conf_path.write_text("\n".join(out) + "\n")
            '
          '')
        ];
      };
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
            UPnP = false;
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
            BTProtocol = "Both";
            DHTEnabled = true;
            PeXEnabled = true;
            LSDEnabled = true;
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
