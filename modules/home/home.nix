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
  ];

  config = lib.mkMerge [
    {
      nixpkgs.overlays = [
        (final: _prev: {
          unstable = import inputs.nixpkgs-unstable {
            system = final.stdenv.hostPlatform.system;
            config.allowUnfree = true;
          };
        })
      ];
      home = {
        packages = with pkgs;
          [
            clang-tools
            gcc
            cmake
            ninja
            gdb
            wtype
            rbw
            pinentry-gnome3
            mullvad-browser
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
        };
        git = {
          enable = true;
          settings.user = {
            name = "woker";
            email = settings.email;
          };
        };
      };
      xdg.desktopEntries = let
        mkWebApp = {
          name,
          genericName,
          icon,
          localUrl,
          tailscalePath,
        }: let
          openTailscale = pkgs.writeShellScript "open-${lib.strings.sanitizeDerivationName name}" ''
            DNS=$(${pkgs.tailscale}/bin/tailscale status --json | ${pkgs.jq}/bin/jq -r .MagicDNSSuffix)
            exec mullvad-browser "https://desktop.''${DNS}${tailscalePath}"
          '';
        in {
          inherit name genericName icon;
          terminal = false;
          exec =
            if settings.hostname == "desktop"
            then "mullvad-browser ${localUrl}"
            else "${openTailscale}";
        };
      in {
        wl-color-picker = {
          exec = "wl-color-picker";
          genericName = "Color Picker";
          name = "Color Picker";
          terminal = false;
        };
        seerr = mkWebApp {
          name = "Seerr";
          genericName = "Media Request Manager";
          icon = "applications-multimedia";
          localUrl = "http://localhost:5055/";
          tailscalePath = "/";
        };
        jellyfin = mkWebApp {
          name = "Jellyfin";
          genericName = "Media Server";
          icon = "jellyfin";
          localUrl = "http://localhost:8096/jellyfin/web/";
          tailscalePath = "/jellyfin/web/";
        };
        sonarr = mkWebApp {
          name = "Sonarr";
          genericName = "TV Series Manager";
          icon = "sonarr";
          localUrl = "http://localhost:8989/sonarr";
          tailscalePath = "/sonarr";
        };
        radarr = mkWebApp {
          name = "Radarr";
          genericName = "Movie Manager";
          icon = "radarr";
          localUrl = "http://localhost:7878/radarr";
          tailscalePath = "/radarr";
        };
        prowlarr = mkWebApp {
          name = "Prowlarr";
          genericName = "Indexer Manager";
          icon = "prowlarr";
          localUrl = "http://localhost:9696/prowlarr";
          tailscalePath = "/prowlarr";
        };
        qbittorrent-webui = mkWebApp {
          name = "qBittorrent";
          genericName = "BitTorrent Client";
          icon = "qbittorrent";
          localUrl = "http://localhost:8080";
          tailscalePath = "/qbit/";
        };
        vaultwarden = {
          name = "Vaultwarden";
          genericName = "Password Manager";
          icon = "bitwarden";
          terminal = false;
          exec = "${pkgs.writeShellScript "open-vaultwarden" ''
            DNS=$(${pkgs.tailscale}/bin/tailscale status --json | ${pkgs.jq}/bin/jq -r .MagicDNSSuffix)
            exec mullvad-browser "https://desktop.''${DNS}:8443"
          ''}";
        };
        opengym = {
          name = "openGym";
          genericName = "Workout Tracker";
          icon = "applications-health";
          terminal = false;
          exec = "${pkgs.writeShellScript "open-opengym" ''
            DNS=$(${pkgs.tailscale}/bin/tailscale status --json | ${pkgs.jq}/bin/jq -r .MagicDNSSuffix)
            exec mullvad-browser "https://desktop.''${DNS}:8444"
          ''}";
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
