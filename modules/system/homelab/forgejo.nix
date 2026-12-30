{
  config,
  lib,
  pkgs,
  settings,
  ...
}: let
  cfg = settings.systemSettings.forgejo or {enable = false;};
in {
  config = lib.mkIf cfg.enable {
    sops.secrets."forgejo-runner-token" = {
      owner = "root";
      mode = "0400";
    };

    security.sudo.extraRules = [
      {
        users = ["forgejo-runner"];
        commands = [
          {
            command = "/run/current-system/sw/bin/nixos-rebuild";
            options = ["NOPASSWD"];
          }
        ];
      }
    ];

    services.forgejo = {
      enable = true;
      database.type = "sqlite3";
      lfs.enable = true;
      settings = {
        server = {
          DOMAIN = "desktop.tailda839b.ts.net";
          ROOT_URL = "https://desktop.tailda839b.ts.net:8448";
          HTTP_ADDR = "127.0.0.1";
          HTTP_PORT = 3002;
          SSH_PORT = 2223;
          START_SSH_SERVER = true;
          BUILTIN_SSH_SERVER_USER = "git";
        };
        service = {
          DISABLE_REGISTRATION = false;
        };
        actions = {
          ENABLED = true;
          DEFAULT_ACTIONS_URL = "https://code.forgejo.org";
        };
      };
    };

    users.users.forgejo-runner = {
      isSystemUser = true;
      group = "forgejo-runner";
    };
    users.groups.forgejo-runner = {};

    systemd.services.forgejo-runner-desktop = {
      after = ["forgejo.service"];
      wants = ["forgejo.service"];
      serviceConfig = {
        DynamicUser = lib.mkForce false;
        User = "forgejo-runner";
        Group = "forgejo-runner";
        NoNewPrivileges = lib.mkForce false;
        RestrictSUIDSGID = lib.mkForce false;
        ProtectSystem = lib.mkForce false;
        ProtectHome = lib.mkForce false;
      };
    };
    services.forgejo-runner = {
      package = pkgs.forgejo-runner;
      instances.desktop = {
        enable = true;
        settings = {
          runner.labels = [
            "nix:host"
            "ubuntu-latest:docker://node:20-bookworm"
          ];
          server.connections.default = {
            url = "http://127.0.0.1:3002";
            uuid = "6c67a886-78e9-4035-b3db-8069c8c3c6cb";
          };
        };
        secrets.server.connections.default.token_url =
          config.sops.secrets."forgejo-runner-token".path;
        hostPackages = with pkgs; [
          bash
          coreutils
          curl
          gawk
          gitMinimal
          gnused
          nodejs
          wget
          nix
          cmake
          ninja
          gcc
          pkg-config
        ];
      };
    };
  };
}
