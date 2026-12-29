{
  config,
  lib,
  pkgs,
  settings,
  ...
}: let
  isDesktop = settings.hostname == "desktop";
in {
  config = lib.mkMerge [
    (lib.mkIf (!isDesktop) {
      sops.templates."nix-substituters.conf" = {
        mode = "0444";
        content = ''
          extra-substituters = https://desktop.${config.sops.placeholder."tailscale-dns"}:8445
          extra-trusted-public-keys = desktop-cache-1:mfPo1HHphnfbQZoLmCx0N5CUYqjtd1Oqs8BQ9Mo+OYs=
        '';
      };

      nix.extraOptions = ''
        !include ${config.sops.templates."nix-substituters.conf".path}
      '';
    })

    (lib.mkIf isDesktop {
      users.users.nix-serve = {
        isSystemUser = true;
        group = "nix-serve";
      };
      users.groups.nix-serve = {};

      sops.secrets."nix-cache-key" = {
        owner = "nix-serve";
        group = "nix-serve";
        mode = "0400";
      };

      services.nix-serve = {
        enable = true;
        package = pkgs.nix-serve-ng;
        bindAddress = "127.0.0.1";
        port = 5000;
        secretKeyFile = config.sops.secrets."nix-cache-key".path;
      };

      systemd.services.nix-serve = {
        after = ["sops-nix.service"];
        serviceConfig = {
          DynamicUser = lib.mkForce false;
          User = "nix-serve";
          Group = "nix-serve";
        };
      };
    })
  ];
}
