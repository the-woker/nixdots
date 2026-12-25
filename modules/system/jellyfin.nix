{
  settings,
  lib,
  ...
}: let
  cfg = settings.systemSettings.jellyfin;
in {
  config = lib.mkIf cfg.enable {
    services.jellyfin = {
      enable = true;
      user = "ratjerky";
      openFirewall = false;
    };

    users.users.ratjerky.extraGroups = ["video" "render"];
  };
}
