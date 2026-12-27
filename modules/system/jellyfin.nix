{
  inputs,
  settings,
  lib,
  ...
}: let
  cfg = settings.systemSettings.jellyfin;
in {
  config = lib.mkIf cfg.enable {
    nixpkgs.overlays = [inputs.jellyfin-theme.overlays.default];

    services.jellyfin = {
      enable = true;
      user = settings.name;
      openFirewall = false;
    };

    users.users.ratjerky.extraGroups = ["video" "render" "jellyfin"];
    systemd.tmpfiles.rules =
      if settings.hostname == "desktop"
      then [
        "d /mnt/media 0775 ${settings.name} jellyfin -"
        "d /mnt/media/movies 0775 ${settings.name} jellyfin -"
        "d /mnt/media/shows 0775 ${settings.name} jellyfin -"
        "d /mnt/media/music 0775 ${settings.name} jellyfin -"
      ]
      else [];
  };
}
