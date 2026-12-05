{
  inputs,
  pkgs,
  lib,
  ...
}: let
  veilaPkg = pkgs.unstable.veila;
in {
  imports = [inputs.veila.homeModules.default];

  programs.veila = {
    enable = true;
    package = veilaPkg;
    service.enable = true;

    idle = {
      enable = true;
      lockAfter = 300;
      lockBeforeSleep = true;
    };
  };

  systemd.user.services = {
    veilad = {
      Unit = {
        Description = "Veila screen lock daemon";
      };
      Service = {
        ExecStart = "${veilaPkg}/bin/veilad";
        ExecStartPost = "${pkgs.bash}/bin/sh -c 'while [ ! -S \"$XDG_RUNTIME_DIR/veila/veilad.sock\" ]; do ${pkgs.coreutils}/bin/sleep 0.02; done'";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install = {
        WantedBy = ["default.target"];
      };
    };

    veila = {
      Unit = {
        After = lib.mkForce ["veilad.service"];
        Requires = lib.mkForce ["veilad.service"];
        PartOf = lib.mkForce [];
      };
      Install = {
        WantedBy = lib.mkForce ["default.target"];
      };
    };
  };
}
