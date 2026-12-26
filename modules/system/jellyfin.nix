{
  settings,
  lib,
  pkgs,
  ...
}: let
  cfg = settings.systemSettings.jellyfin;
  abyssSrc = pkgs.fetchFromGitHub {
    owner = "AumGupta";
    repo = "abyss-jellyfin";
    rev = "v1.2.3";
    hash = "sha256-tzXgVk1HKiBi5BAibD8LjJ/qTBEEGZjDEpV1LIOyeVg=";
  };
in {
  config = lib.mkIf cfg.enable {
    nixpkgs.overlays = [
      (final: prev: {
        jellyfin-web = prev.jellyfin-web.overrideAttrs (oldAttrs: {
          installPhase =
            (oldAttrs.installPhase or "")
            + ''
              mkdir -p $out/share/jellyfin-web/ui
              cp ${abyssSrc}/abyss.css $out/share/jellyfin-web/ui/
              cp ${abyssSrc}/scripts/spotlight/spotlight.html $out/share/jellyfin-web/ui/
              cp ${abyssSrc}/scripts/spotlight/spotlight.css $out/share/jellyfin-web/ui/
              cp ${abyssSrc}/scripts/spotlight/spotlight-loader.js $out/share/jellyfin-web/ui/

              substituteInPlace $out/share/jellyfin-web/index.html \
                --replace-fail '</head>' '<link rel="stylesheet" href="ui/abyss.css"></head>' \
                --replace-fail '</body>' '<script src="ui/spotlight-loader.js" data-abyss-spotlight></script></body>'
            '';
        });
      })
    ];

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
