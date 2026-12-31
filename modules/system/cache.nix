{
  config,
  lib,
  pkgs,
  settings,
  ...
}: let
  isDesktop = settings.hostname == "desktop";

  postBuildSign = pkgs.writeShellScript "nix-post-build-sign" ''
    set -eu
    set -f # disable globbing
    export IFS=' '
    if [ -n "$OUT_PATHS" ]; then
      exec ${config.nix.package}/bin/nix store sign \
        --key-file ${config.sops.secrets."nix-cache-key".path} \
        $OUT_PATHS
    fi
  '';
in {
  config = lib.mkMerge [
    (lib.mkIf (!isDesktop) {
      sops.templates."nix-substituters.conf" = {
        mode = "0444";
        content = ''
          extra-substituters = https://desktop.${config.sops.placeholder."tailscale-dns"}:8445?priority=10
          extra-trusted-public-keys = desktop-cache-1:mfPo1HHphnfbQZoLmCx0N5CUYqjtd1Oqs8BQ9Mo+OYs=
        '';
      };

      nix.extraOptions = ''
        !include ${config.sops.templates."nix-substituters.conf".path}
      '';

      nix.distributedBuilds = true;
      nix.settings.builders-use-substitutes = true;

      nix.buildMachines = [
        {
          hostName = "nix-builder-desktop";
          system = "x86_64-linux";
          protocol = "ssh-ng";
          maxJobs = 10;
          speedFactor = 4;
          supportedFeatures = ["nixos-test" "benchmark" "big-parallel" "kvm"];
          mandatoryFeatures = [];
        }
      ];

      sops.secrets."ssh-private-root" = {
        key = "ssh-private";
        owner = "root";
        mode = "0400";
      };

      programs.ssh.extraConfig = ''
        Host desktop.tailda839b.ts.net nix-builder-desktop
          HostName desktop.tailda839b.ts.net
          User ${settings.name}
          Port 22
          IdentityFile ${config.sops.secrets."ssh-private-root".path}
          IdentitiesOnly yes
          StrictHostKeyChecking accept-new
          ConnectTimeout 5
      '';
    })

    (lib.mkIf isDesktop {
      networking.hosts."100.76.32.123" = ["desktop.tailda839b.ts.net"];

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

      nix.settings.post-build-hook = postBuildSign;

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
