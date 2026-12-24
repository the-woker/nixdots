{pkgs, ...}: let
  jsonFormat = pkgs.formats.json {};
  colorBar = "{#90}  {#31}  {#32}  {#33}  {#34}  {#35}  {#36}  {#37}";
in {
  xdg.configFile."fastfetch/ascii.txt".source = ./ascii.txt;
  xdg.configFile."fastfetch/config.jsonc".source = jsonFormat.generate "fastfetch-config.jsonc" {
    "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";
    logo = {
      source = "$HOME/.config/fastfetch/ascii.txt";
      height = 18;
      padding = {
        top = 2;
      };
    };
    display = {
      separator = " ";
    };
    modules = [
      {
        type = "custom";
        format = colorBar;
      }
      "break"
      {
        type = "title";
        keyWidth = 10;
      }
      "break"
      {
        type = "os";
        key = " ";
        keyColor = "34";
      }
      {
        type = "kernel";
        key = " ";
        keyColor = "34";
      }
      {
        type = "shell";
        key = " ";
        keyColor = "34";
      }
      {
        type = "terminal";
        key = " ";
        keyColor = "34";
      }
      {
        type = "wm";
        key = " ";
        keyColor = "34";
      }
      {
        type = "display";
        key = " ";
        keyColor = "34";
      }
      {
        type = "cpu";
        format = "{name}";
        key = "   ";
        keyColor = "34";
      }
      {
        type = "gpu";
        format = "{name}";
        key = " ";
        keyColor = "34";
      }
      {
        type = "memory";
        key = "   ";
        keyColor = "34";
      }
      {
        type = "swap";
        key = "   ";
        keyColor = "34";
      }
      {
        type = "disk";
        key = " ";
        keyColor = "34";
      }
      {
        type = "command";
        key = "   ";
        keyColor = "34";
        text = "birth_install=$(stat -c %W /); current=$(date +%s); time_progression=$((current - birth_install)); days_difference=$((time_progression / 86400)); echo $days_difference days";
      }
      "break"
      {
        type = "custom";
        format = colorBar;
      }
    ];
  };
}
