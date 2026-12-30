{pkgs, ...}: let
  iniFormat = pkgs.formats.ini {};
in {
  programs.foot.enable = true;
  xdg.configFile."foot/foot.ini".source = iniFormat.generate "foot-config.ini" {
    main = {
      font = "Caelusevka Nerd Font Mono:size=12";
    };
    security = {
      osc52 = "enabled";
    };

    colors-dark = {
      alpha = 0.5;
      background = "000000";
      foreground = "e0e0e0";

      regular0 = "000000";
      regular1 = "d72638"; # red
      regular2 = "87b379"; # green
      regular3 = "e5c179"; # yellow
      regular4 = "a8201a"; # deep red (replaces blue for a red/black look)
      regular5 = "b04b57"; # crimson/rose
      regular6 = "d72638"; # red accent
      regular7 = "b3b8c3"; # light gray

      # Bright colors (8-15)
      bright0 = "4a4a4a"; # dark gray
      bright1 = "ff3b4e"; # bright red
      bright2 = "87b379"; # bright green
      bright3 = "e5c179"; # bright yellow
      bright4 = "ff3b4e"; # bright red
      bright5 = "d72638"; # bright crimson
      bright6 = "ff3b4e"; # bright red accent
      bright7 = "ffffff"; # white
    };
  };
}
