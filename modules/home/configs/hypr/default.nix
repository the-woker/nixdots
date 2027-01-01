{
  lib,
  settings,
  pkgs,
  ...
}: let
  cfg = settings.homeSettings.hypr;
in {
  imports = [./hyprlock.nix ./hyprland.nix];
}
