{
  settings,
  lib,
  pkgs,
  inputs,
  ...
}: let
  targetSystem = pkg: pkg.packages.x86_64-linux.default;
  cfg = settings.systemSettings.sops;
in {
  imports = [
    ./theme.nix
    ./zsh.nix
    ./configs
    ./librewolf.nix
  ];

  config = lib.mkMerge [
    {
      home = {
        packages = with pkgs;
          [
            clang-tools
            gcc
            cmake
            ninja
            gdb
            lazygit
            inputs.home-manager.packages.${pkgs.stdenv.hostPlatform.system}.default
          ]
          ++ map targetSystem (
            with inputs; [
              nvim
              fetch
            ]
          );
        enableNixpkgsReleaseCheck = false;
        username = settings.name;
        homeDirectory = "/home/${settings.name}";
        stateVersion = "26.05";
      };

      programs = {
        home-manager.enable = true;
        ssh = {
          enable = true;
          enableDefaultConfig = false;
          settings = lib.mkMerge [
            {
              "desktop-forgejo" = {
                HostName = "desktop.tailda839b.ts.net";
                User = "git";
                Port = 2223;
              };
            }
            (lib.mkIf (settings.hostname == "thinkpad") {
              "desktop-i2p" = {
                HostName = "127.0.0.1";
                Port = 2222;
                User = settings.name;
                RequestTTY = "yes";
                RemoteCommand = "tmux new-session -A -s main";
                ServerAliveInterval = 15;
                ServerAliveCountMax = 3;
              };
            })
            (lib.mkIf cfg.enable {
              "*" = {
                IdentityFile = "/run/secrets/ssh-private";
              };
            })
          ];
        };
        git = {
          enable = true;
          settings = {
            user = {
              name = "woker";
              email = settings.email;
            };
            pull.rebase = true;
          };
        };
      };
      xdg.desktopEntries = let
        mkWebApp = {
          name,
          genericName,
          icon,
          tailscalePath,
        }: {
          inherit name genericName icon;
          terminal = false;
          exec = "${pkgs.writeShellScript "open-${lib.strings.sanitizeDerivationName name}" ''
            DNS=$(tr -d '\r\n' < /run/secrets/tailscale-dns)
            exec librewolf "https://desktop.''${DNS}${tailscalePath}"
          ''}";
        };
      in {
        wl-color-picker = {
          exec = "wl-color-picker";
          genericName = "Color Picker";
          name = "Color Picker";
          terminal = false;
        };
        hyprlock = {
          exec = "hyprlock";
          genericName = "Lock";
          name = "hyprlock";
          terminal = false;
        };

        actions = mkWebApp {
          name = "Forgejo Actions";
          genericName = "Forgejo Actions";
          icon = "applications-multimedia";
          tailscalePath = ":8448/ratjerky/nixdots/actions";
        };
        seerr = mkWebApp {
          name = "Seerr";
          genericName = "Media Request Manager";
          icon = "applications-multimedia";
          tailscalePath = "/";
        };
        jellyfin = mkWebApp {
          name = "Jellyfin";
          genericName = "Media Server";
          icon = "jellyfin";
          tailscalePath = "/jellyfin/web/";
        };
        sonarr = mkWebApp {
          name = "Sonarr";
          genericName = "TV Series Manager";
          icon = "sonarr";
          tailscalePath = "/sonarr";
        };
        radarr = mkWebApp {
          name = "Radarr";
          genericName = "Movie Manager";
          icon = "radarr";
          tailscalePath = "/radarr";
        };

        lidarr = mkWebApp {
          name = "Lidarr";
          genericName = "Musci Manager";
          icon = "Lidarr";
          tailscalePath = "/lidarr";
        };
        prowlarr = mkWebApp {
          name = "Prowlarr";
          genericName = "Indexer Manager";
          icon = "prowlarr";
          tailscalePath = "/prowlarr";
        };
        qbittorrent-webui = mkWebApp {
          name = "qBittorrent";
          genericName = "BitTorrent Client";
          icon = "qbittorrent";
          tailscalePath = "/qbit/";
        };
        vaultwarden = mkWebApp {
          name = "Vaultwarden";
          genericName = "Password Manager";
          icon = "bitwarden";
          tailscalePath = ":8443";
        };
        opengym = mkWebApp {
          name = "openGym";
          genericName = "Workout Tracker";
          icon = "applications-health";
          tailscalePath = ":8444";
        };
        adguard = mkWebApp {
          name = "AdGuard Home";
          genericName = "Network Ad Blocker & DNS";
          icon = "security-high";
          tailscalePath = ":8446";
        };
        beszel = mkWebApp {
          name = "Beszel";
          genericName = "Server Monitoring";
          icon = "utilities-system-monitor";
          tailscalePath = ":8447";
        };

        forgejo = mkWebApp {
          name = "Forgejo";
          genericName = "Self-Hosted Git & CI";
          icon = "git";
          tailscalePath = ":8448";
        };

        slskd = mkWebApp {
          name = "slskd";
          genericName = "Soulseek Client";
          icon = "applications-multimedia";
          tailscalePath = "/slskd/";
        };
      };

      services.mpris-proxy.enable = true;
    }
    (lib.mkIf cfg.enable {
      programs.ssh.settings = {
        "*" = {
          IdentityFile = "/run/secrets/ssh-private";
        };
      };
    })
  ];
}
