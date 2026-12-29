{
  pkgs,
  lib,
  settings,
  ...
}: let
  cfg = settings.systemSettings.font;
  caelusevka = pkgs.iosevka.override {
    set = "Caelusevka";
    privateBuildPlan = builtins.readFile ./private-build-plans.toml;
  };

  caelusevka-nerd =
    pkgs.runCommand "caelusevka-nerd-font" {
      nativeBuildInputs = [pkgs.nerd-font-patcher];
    } ''
      mkdir -p $out/share/fonts/truetype
      for f in ${caelusevka}/share/fonts/truetype/*.ttf; do
        nerd-font-patcher --complete --careful "$f" -out $out/share/fonts/truetype
      done
    '';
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
        caelusevka-nerd
        nerd-fonts.jetbrains-mono
        nerd-fonts.caskaydia-cove
      ];
    };
  };
}
