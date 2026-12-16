{
  pkgs,
  lib,
  settings,
  ...
}: let
  cfg = settings.systemSettings.font;
in {
  config = lib.mkIf cfg.enable {
    fonts = {
      enableDefaultPackages = true;
      fontconfig = {
        enable = true;
        defaultFonts = {
          monospace = [
            "JetBrainsMono Nerd Font Mono"
          ];
        };
      };
      packages = with pkgs; [
        nerd-fonts.jetbrains-mono
        nerd-fonts.caskaydia-cove
      ];
    };
  };
}
