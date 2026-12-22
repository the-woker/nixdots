{
  lib,
  settings,
  pkgs,
  ...
}: let
  cfg = settings.systemSettings.network;
in {
  config = lib.mkIf cfg.enable {
    networking = {
      networkmanager.enable = true;
      firewall = {
        enable = true;
        allowedTCPPorts = [
          7000
          7001
          7100
          22
          5353
          53317
        ];
        allowedUDPPorts = [
          5353
          6000
          6001
          7011
        ];
        interfaces."eno0".allowedTCPPorts = [8096];
      };
    };
    programs.localsend = {
      enable = true;
      openFirewall = true;
      package = pkgs.localsend.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or []) ++ [pkgs.makeWrapper];
        postFixup =
          (old.postFixup or "")
          + ''
            wrapProgram $out/bin/localsend_app \
              --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath [pkgs.zlib]}"
          '';
      });
    };
  };
}
