{pkgs, ...}: {
  programs.ghostty = {
    enable = true;

    settings = {
      font-family = "CaskaydiaCove Nerd Font Mono";
      font-size = 13;
      confirm-close-surface = false;
      clipboard-read = "allow";
      clipboard-write = "allow";
      scrollback-limit = 1000000; # ~1 MB per surface instead of 10 MB
      background-opacity = 0.5;
      background-blur = true;
      background = "#000000";
      foreground = "#e0e0e0";

      palette = [
        "0=#000000"
        "1=#d72638" # red
        "2=#87b379" # green
        "3=#e5c179" # yellow
        "4=#a8201a" # deep red (replaces blue for a red/black look)
        "5=#b04b57" # crimson/rose
        "6=#d72638" # red accent
        "7=#b3b8c3" # light gray
        # Bright colors (8-15)
        "8=#4a4a4a" # dark gray
        "9=#ff3b4e" # bright red
        "10=#87b379" # bright green
        "11=#e5c179" # bright yellow
        "12=#ff3b4e" # bright red
        "13=#d72638" # bright crimson
        "14=#ff3b4e" # bright red accent
        "15=#ffffff" # white
      ];
    };
  };
}
