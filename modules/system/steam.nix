{
  pkgs,
  lib,
  settings,
  ...
}: let
  cfg = settings.systemSettings.steam;
in {
  config = lib.mkIf cfg.enable {
    programs.steam = {
      enable = true;
      gamescopeSession.enable = true;
      extest.enable = true;

      package = pkgs.steam.override {
        extraEnv = {
        };
      };

      extraPackages = with pkgs; [
        gamescope
        gamemode
      ];

      extraCompatPackages = with pkgs; [
        steamtinkerlaunch
        proton-ge-bin
      ];
    };

    services.udev.extraRules = ''
      ATTRS{name}=="*DualSense*Touchpad*", ENV{ID_INPUT_MOUSE}="", ENV{ID_INPUT_TOUCHPAD}=""
    '';
  };
}
